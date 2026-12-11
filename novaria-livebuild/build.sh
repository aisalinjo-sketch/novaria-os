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

# Check branding packages (created by create-debs.sh)
echo "📦 Checking branding packages..."
if [[ ! -d "${BRANDING_DIR}/packages" ]]; then
    echo "❌ Branding packages not found at ${BRANDING_DIR}/packages"
    echo "   Run create-debs.sh first (from novaria-branding/)"
    exit 1
fi

if ! ls "${BRANDING_DIR}/packages"/*.deb >/dev/null 2>&1; then
    echo "❌ No .deb packages found in ${BRANDING_DIR}/packages"
    echo "   Run create-debs.sh first (from novaria-branding/)"
    exit 1
fi

# Copy branding .deb packages to chroot packages directory
echo "📦 Copying branding packages..."
mkdir -p "${BUILD_DIR}/config/packages.chroot"
cp "${BRANDING_DIR}/packages"/*.deb "${BUILD_DIR}/config/packages.chroot/" 2>/dev/null || true

# Create output directory
mkdir -p "${OUTPUT_DIR}"

# Clean previous build
echo "🧹 Cleaning previous build..."
cd "${BUILD_DIR}"
lb clean --all 2>/dev/null || true

# Configure
echo "⚙️  Configuring live-build..."
lb config

# Build
echo "🔨 Building ISO (this may take 15-30 minutes)..."
echo "   Build directory: ${BUILD_DIR}"
echo "   Output directory: ${OUTPUT_DIR}"
echo

lb build 2>&1 | tee "${OUTPUT_DIR}/build.log"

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