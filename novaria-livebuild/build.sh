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

# Check live-build
if ! command -v lb &> /dev/null; then
    echo "📦 Installing live-build..."
    apt-get update && apt-get install -y live-build live-boot live-config
fi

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

# Set live-build cache to local empty directory to avoid runner image cache
export LB_CACHE="${BUILD_DIR}/.lb-cache"
export LB_BOOTSTRAP_CACHE="${BUILD_DIR}/.lb-bootstrap-cache"
export LB_CACHE_PACKAGES="${BUILD_DIR}/.lb-package-cache"
export LB_CACHE_STAGES="${BUILD_DIR}/.lb-stage-cache"
rm -rf "${LB_CACHE}" "${LB_BOOTSTRAP_CACHE}" "${LB_CACHE_PACKAGES}" "${LB_CACHE_STAGES}" 2>/dev/null || true
mkdir -p "${LB_CACHE}" "${LB_BOOTSTRAP_CACHE}" "${LB_CACHE_PACKAGES}" "${LB_CACHE_STAGES}"

# Clean previous build
echo "🧹 Cleaning previous build..."
cd "${BUILD_DIR}"
lb clean --purge 2>/dev/null || true
rm -rf cache chroot binary .build 2>/dev/null || true

# Configure
echo "⚙️  Configuring live-build..."
lb config

# Fix sources.list to exclude backports (live-build 3.x adds it by default)
echo "🔧 Fixing sources.list to exclude backports..."
mkdir -p "${BUILD_DIR}/config/archives"
cat > "${BUILD_DIR}/config/archives/live.list.bootstrap" << 'EOF'
deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
EOF
cat > "${BUILD_DIR}/config/archives/live.list.chroot" << 'EOF'
deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
EOF

# Ensure gpg is installed in chroot for package verification
echo "🔧 Adding gpg to package list..."
mkdir -p "${BUILD_DIR}/config/package-lists"
cat > "${BUILD_DIR}/config/package-lists/novaria.list.chroot" << 'EOF'
gpg
EOF

# Override sources.list after lb config to remove backports
echo "🔧 Overriding main sources.list..."
cat > "${BUILD_DIR}/config/archives/live.list" << 'EOF'
deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
EOF

# Add hook to remove backports from sources.list AFTER chroot_archives phase (before apt update)
echo "🔧 Adding hook to fix sources.list in chroot_archives phase..."
mkdir -p "${BUILD_DIR}/config/hooks"
cat > "${BUILD_DIR}/config/hooks/zz-fix-sources.hook.chroot_archives" << 'EOF'
#!/bin/bash
# Remove backports from sources.list after it's generated
sed -i '/backports/d' /etc/apt/sources.list
sed -i '/backports/d' /etc/apt/sources.list.d/*.list 2>/dev/null || true
echo "Fixed sources.list:"
cat /etc/apt/sources.list
EOF
chmod +x "${BUILD_DIR}/config/hooks/zz-fix-sources.hook.chroot_archives"

# Generate Packages index for local packages
echo "🔧 Generating Packages index for local packages..."
mkdir -p "${BUILD_DIR}/config/packages.chroot"
cd "${BUILD_DIR}/config/packages.chroot"
dpkg-scanpackages . /dev/null > Packages 2>/dev/null || true
gzip -k -f Packages 2>/dev/null || true

# Allow unsigned local packages - add trusted=yes to sources.list entry
echo "🔧 Configuring trusted local packages..."
mkdir -p "${BUILD_DIR}/config/archives"
cat > "${BUILD_DIR}/config/archives/live-local.list.chroot" << 'EOF'
deb [trusted=yes] file:/root/packages ./
EOF

# Also add apt config for unauthenticated
mkdir -p "${BUILD_DIR}/config/apt"
cat > "${BUILD_DIR}/config/apt/99local-trusted" << 'EOF'
APT::Get::AllowUnauthenticated "true";
EOF

# Remove bootstrap cache right before build (runner image may have pre-populated cache)
echo "🧹 Removing bootstrap cache..."
sudo rm -rf /var/cache/live 2>/dev/null || true
sudo rm -rf /var/lib/live 2>/dev/null || true
sudo rm -rf "${LB_CACHE}/bootstrap" 2>/dev/null || true
sudo rm -rf "${LB_BOOTSTRAP_CACHE}" 2>/dev/null || true

# Also clean bootstrap cache via live-build command
echo "🧹 Cleaning bootstrap cache via lb_bootstrap_cache..."
lb_bootstrap_cache clean 2>/dev/null || true

# Build - run steps manually to fix sources.list after bootstrap cache restore
echo "🔨 Building ISO (this may take 15-30 minutes)..."
echo "   Build directory: ${BUILD_DIR}"
echo "   Output directory: ${OUTPUT_DIR}"
echo

# Run bootstrap steps manually to intercept between cache restore and debootstrap
echo "📦 Running bootstrap..."
lb_bootstrap_cache restore 2>/dev/null || true
lb_bootstrap_copy

# Fix sources.list in chroot after bootstrap cache restore (before debootstrap)
echo "🔧 Fixing sources.list in chroot after bootstrap..."
cat > "${BUILD_DIR}/chroot/etc/apt/sources.list" << 'EOF'
deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
EOF

# Continue with debootstrap
lb_bootstrap_debootstrap

# Run remaining build steps
echo "📦 Running remaining build steps..."
lb_chroot
lb_binary

# Check result
if [[ -f "${BUILD_DIR}/live-image-amd64.hybrid.iso" ]]; then
    ISO_NAME="novaria-os-$(date +%Y%m%d)-amd64.iso"
    mv "${BUILD_DIR}/live-image-amd64.hybrid.iso" "${OUTPUT_DIR}/${ISO_NAME}"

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

# Check result
if [[ -f "${BUILD_DIR}/live-image-amd64.hybrid.iso" ]]; then
    ISO_NAME="novaria-os-$(date +%Y%m%d)-amd64.iso"
    mv "${BUILD_DIR}/live-image-amd64.hybrid.iso" "${OUTPUT_DIR}/${ISO_NAME}"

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