#!/bin/bash
# Novaria OS ISO Builder
# Builds a bootable Novaria OS ISO using live-build
# Works locally and in CI (GitHub Actions)

set -euo pipefail

# Detect repo root (works locally and in CI)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${SCRIPT_DIR}"
OUTPUT_DIR="${REPO_ROOT}/novaria-iso-output"
BRANDING_DIR="${REPO_ROOT}/novaria-branding"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Novaria OS ISO Builder                                       ║"
echo "║  Building Debian 13 (Trixie) + KDE Plasma + Novaria branding ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo
echo "   Repo root:    ${REPO_ROOT}"
echo "   Build dir:    ${BUILD_DIR}"
echo "   Branding dir: ${BRANDING_DIR}"
echo "   Output dir:   ${OUTPUT_DIR}"
echo

# Check root
if [[ $EUID -ne 0 ]]; then
    echo "❌ This script must be run as root (use sudo)"
    exit 1
fi

# Purge Ubuntu live-build (has Ubuntu bootstrap cache) and install from Debian
echo "📦 Replacing Ubuntu live-build with Debian version..."
apt-get purge -y live-build live-boot live-config 2>/dev/null || true
apt-get autoremove -y 2>/dev/null || true
rm -rf /var/cache/live /var/lib/live /usr/share/live/build 2>/dev/null || true

# Add Debian GPG keys manually
echo "🔑 Adding Debian GPG keys..."
apt-get update
apt-get install -y debian-archive-keyring
# Also add keys from Debian keyring directly
gpg --keyserver keyserver.ubuntu.com --recv-keys 6ED0E7B82643E131 78DBA3BC47EF2265 762F67A0B2C39DE4 2>/dev/null || true
gpg --export 6ED0E7B82643E131 78DBA3BC47EF2265 762F67A0B2C39DE4 2>/dev/null | tee /etc/apt/trusted.gpg.d/debian-archive.gpg >/dev/null || true

# Install debian-archive-keyring and add Debian repository
echo "deb http://deb.debian.org/debian trixie main" > /etc/apt/sources.list.d/debian-live-build.list
apt-get update
apt-get install -y -t trixie live-build live-boot live-config
rm /etc/apt/sources.list.d/debian-live-build.list
apt-get update

# Check branding packages
echo "📦 Copying branding packages..."
mkdir -p "${BUILD_DIR}/config/packages.chroot"
if [[ -d "${BRANDING_DIR}/packages" ]] && ls "${BRANDING_DIR}/packages"/*.deb >/dev/null 2>&1; then
    cp "${BRANDING_DIR}/packages"/*.deb "${BUILD_DIR}/config/packages.chroot/"
elif ! ls "${BUILD_DIR}/config/packages.chroot"/*.deb >/dev/null 2>&1; then
    echo "❌ No branding .deb packages found"
    echo "   Build packages with ../novaria-branding/packaging/create-debs.sh"
    echo "   or place them in novaria-livebuild/config/packages.chroot/"
    exit 1
fi

# Create output directory
mkdir -p "${OUTPUT_DIR}"

# Remove system live-build cache completely (runner image has Ubuntu bootstrap cache)
echo "🧹 Removing system live-build cache..."
sudo rm -rf /var/cache/live 2>/dev/null || true
sudo rm -rf /var/lib/live 2>/dev/null || true
sudo rm -rf /tmp/live 2>/dev/null || true

# Disable live-build cache (--cache only accepts true/false in v3.x)
export LB_CACHE="false"
export LB_BOOTSTRAP_CACHE="false"
export LB_CACHE_PACKAGES="false"
export LB_CACHE_STAGES="false"

# Clean previous build artifacts (keep config/ for lb config to read package lists)
echo "🧹 Cleaning previous build artifacts..."
cd "${BUILD_DIR}"
rm -rf cache chroot binary .build 2>/dev/null || true

# Remove any bootstrap cache
sudo rm -rf /var/cache/live 2>/dev/null || true
sudo rm -rf /var/lib/live 2>/dev/null || true

# Run lb config FIRST to process package lists from config/package-lists/
echo "⚙️  Running lb config to process package lists..."
lb config

# Manually generate package lists in config/package-lists.chroot/ from auto/package-lists/
# (live-build 3.x should do this automatically but doesn't seem to)
echo "🔧 Generating package lists for chroot..."
mkdir -p "${BUILD_DIR}/config/package-lists.chroot"
for pkg_list in "${BUILD_DIR}/auto/package-lists/"*; do
    if [[ -f "$pkg_list" ]]; then
        list_name=$(basename "$pkg_list")
        cp "$pkg_list" "${BUILD_DIR}/config/package-lists.chroot/${list_name}.list"
        echo "  Added package list: ${list_name}.list"
    fi
done

# Also generate for binary (same as chroot for live system)
mkdir -p "${BUILD_DIR}/config/package-lists.binary"
for pkg_list in "${BUILD_DIR}/auto/package-lists/"*; do
    if [[ -f "$pkg_list" ]]; then
        list_name=$(basename "$pkg_list")
        cp "$pkg_list" "${BUILD_DIR}/config/package-lists.binary/${list_name}.list"
    fi
done

# Debug: show what package lists were created
echo "🔍 Package lists in config/package-lists.chroot/:"
ls -la "${BUILD_DIR}/config/package-lists.chroot/"
for f in "${BUILD_DIR}/config/package-lists.chroot/"*; do
    echo "  --- $(basename "$f") ---"
    head -5 "$f"
done

# Now restore our custom config files (hooks, includes, apt, archives) that lb config overwrote
echo "🔧 Restoring custom config files..."

# Restore archives config (sources.list)
mkdir -p "${BUILD_DIR}/config/archives"
cat > "${BUILD_DIR}/config/archives/live.list.bootstrap" << 'EOF'
deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
EOF
cat > "${BUILD_DIR}/config/archives/live.list.chroot" << 'EOF'
deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
EOF
cat > "${BUILD_DIR}/config/archives/live.list" << 'EOF'
deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
EOF
cat > "${BUILD_DIR}/config/archives/live-local.list.chroot" << 'EOF'
deb [trusted=yes] file:/root/packages ./
EOF

# Restore apt config
mkdir -p "${BUILD_DIR}/config/apt"
cat > "${BUILD_DIR}/config/apt/99local-trusted" << 'EOF'
APT::Get::AllowUnauthenticated "true";
EOF

# Restore hooks
mkdir -p "${BUILD_DIR}/config/hooks/chroot"
cat > "${BUILD_DIR}/config/hooks/chroot/zz-fix-sources.hook.chroot_archives" << 'EOF'
#!/bin/bash
# Remove backports from sources.list after it's generated
sed -i '/backports/d' /etc/apt/sources.list
sed -i '/backports/d' /etc/apt/sources.list.d/*.list 2>/dev/null || true
echo "Fixed sources.list:"
cat /etc/apt/sources.list
EOF
chmod +x "${BUILD_DIR}/config/hooks/chroot/zz-fix-sources.hook.chroot_archives"

# Ensure local packages index exists (for branding .deb files)
echo "🔧 Generating Packages index for local packages..."
mkdir -p "${BUILD_DIR}/config/packages.chroot"
cd "${BUILD_DIR}/config/packages.chroot"
dpkg-scanpackages . /dev/null > Packages 2>/dev/null || true
gzip -k -f Packages 2>/dev/null || true

# Remove bootstrap cache right before build
echo "🧹 Removing bootstrap cache..."
sudo rm -rf /var/cache/live 2>/dev/null || true
sudo rm -rf /var/lib/live 2>/dev/null || true

# Also clean bootstrap cache via live-build command
echo "🧹 Cleaning bootstrap cache via lb_bootstrap_cache..."
lb_bootstrap_cache clean 2>/dev/null || true

# Start aggressive background process to continuously fix chroot sources.list
echo "🔧 Starting aggressive chroot sources.list fixer..."
(
    while true; do
        # Fix sources.list in all possible chroot locations
        for chroot_dir in "${BUILD_DIR}/chroot" "/var/lib/live/build/chroot" "/tmp/live-chroot"*; do
            if [[ -f "${chroot_dir}/etc/apt/sources.list" ]]; then
                if grep -q "archive.ubuntu.com" "${chroot_dir}/etc/apt/sources.list" 2>/dev/null; then
                    echo "Fixing sources.list in ${chroot_dir}..."
                    cat > "${chroot_dir}/etc/apt/sources.list" << 'EOF'
deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
EOF
                fi
            fi
        done
        sleep 0.1
    done
) &
FIXER_PID=$!

# Build
echo "🔨 Building ISO (this may take 15-30 minutes)..."
echo "   Build directory: ${BUILD_DIR}"
echo "   Output directory: ${OUTPUT_DIR}"
echo

lb build 2>&1 | tee "${OUTPUT_DIR}/build.log"

# Find the ISO (may be in build dir or current dir)
echo "🔍 Looking for ISO file..."
find "${BUILD_DIR}" -name "*.iso" -type f 2>/dev/null | head -5
ISO_FILE=$(find "${BUILD_DIR}" -name "live-image-*.hybrid.iso" -type f 2>/dev/null | head -1)

# Check result
if [[ -n "${ISO_FILE}" && -f "${ISO_FILE}" ]]; then
    ISO_NAME="novaria-os-$(date +%Y%m%d)-amd64.iso"
    mv "${ISO_FILE}" "${OUTPUT_DIR}/${ISO_NAME}"

    # Generate checksums
    cd "${OUTPUT_DIR}"
    sha256sum "${ISO_NAME}" > "${ISO_NAME}.sha256"

    echo
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║  ✓ ISO build successful!                                      ║"
    echo "║                                                              ║"
    echo "║  Output: ${OUTPUT_DIR}/${ISO_NAME}                    ║"
    echo "║  Size: $(du -h "${OUTPUT_DIR}/${ISO_NAME}" | cut -f1)                                        ║"
    echo "║  SHA256: $(cat "${OUTPUT_DIR}/${ISO_NAME}.sha256" | cut -d' ' -f1)                                    ║"
    echo "║                                                              ║"
    echo "║  Test with:                                                   ║"
    echo "║    qemu-system-x86_64 -m 4G -cdrom ${OUTPUT_DIR}/${ISO_NAME}  ║"
    echo "║                                                              ║"
    echo "║  Write to USB:                                                ║"
    echo "║    sudo dd if=${OUTPUT_DIR}/${ISO_NAME} of=/dev/sdX bs=4M status=progress  ║"
    echo "╚═══════════════════════════════════════════════════════════════════╝"
else
    echo "❌ Build failed. Check ${OUTPUT_DIR}/build.log for details."
    exit 1
fi