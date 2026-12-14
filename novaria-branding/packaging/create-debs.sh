#!/bin/bash
# Build .deb packages from Novaria branding for live-build

set -euo pipefail

BRAND_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${BRAND_DIR}/deb-build"
OUTPUT_DIR="${BRAND_DIR}/packages"
VERSION="1.0.0"
ARCH="amd64"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Novaria OS .deb Package Builder                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo

# Check dependencies
for cmd in dpkg-deb fakeroot; do
    if ! command -v "$cmd" &> /dev/null; then
        echo "❌ $cmd not found. Install with: sudo apt install dpkg-dev fakeroot"
        exit 1
    fi
done

mkdir -p "${BUILD_DIR}"
mkdir -p "${OUTPUT_DIR}"

# Clean previous builds
rm -rf "${BUILD_DIR}"/*

# ============================================================================
# Function to build a package
# ============================================================================
build_package() {
    local pkg_name="$1"
    local src_dir="$2"
    local install_prefix="$3"
    local description="$4"
    local depends="$5"

    echo "📦 Building ${pkg_name}..."

    local pkg_dir="${BUILD_DIR}/${pkg_name}"
    local debian_dir="${pkg_dir}/DEBIAN"
    local data_dir="${pkg_dir}${install_prefix}"

    mkdir -p "${debian_dir}"
    mkdir -p "${data_dir}"

    # Copy source files
    cp -r "${src_dir}"/* "${data_dir}/"

    # Create control file
    cat > "${debian_dir}/control" << EOF
Package: ${pkg_name}
Version: ${VERSION}
Section: x11
Priority: optional
Architecture: ${ARCH}
Depends: ${depends}
Maintainer: Novaria OS Team <team@novaria.example>
Description: ${description}
 Novaria OS branding - minimal technical aesthetic for Debian-based distribution.
 Debian refined for developers.
Homepage: https://novaria.example
EOF

    # Create postinst if needed
    if [[ -f "${src_dir}/postinst" ]]; then
        cp "${src_dir}/postinst" "${debian_dir}/postinst"
        chmod 755 "${debian_dir}/postinst"
    fi

    # Build
    fakeroot dpkg-deb --build "${pkg_dir}" "${OUTPUT_DIR}/${pkg_name}_${VERSION}_${ARCH}.deb"

    echo "   ✓ ${OUTPUT_DIR}/${pkg_name}_${VERSION}_${ARCH}.deb"
}

# ============================================================================
# Build all packages
# ============================================================================

# Plasma theme
build_package \
    "novaria-plasma-theme" \
    "${BRAND_DIR}/themes/novaria-plasma" \
    "/usr/share/plasma/desktoptheme/novaria" \
    "Novaria Plasma desktop theme" \
    "plasma-desktop (>= 5.27)"

# SDDM theme
build_package \
    "novaria-sddm-theme" \
    "${BRAND_DIR}/sddm/novaria" \
    "/usr/share/sddm/themes/novaria" \
    "Novaria SDDM login theme" \
    "sddm (>= 0.19)"

# KSplash theme
build_package \
    "novaria-ksplash-theme" \
    "${BRAND_DIR}/splash/novaria-splash" \
    "/usr/share/plasma/look-and-feel/novaria-splash" \
    "Novaria KSplash boot splash theme" \
    "plasma-workspace (>= 5.27)"

# Lock screen theme
build_package \
    "novaria-lockscreen-theme" \
    "${BRAND_DIR}/lockscreen/novaria-lock" \
    "/usr/share/plasma/lockscreen/novaria-lock" \
    "Novaria Plasma lock screen theme" \
    "plasma-workspace (>= 5.27)"

# Plymouth theme
build_package \
    "novaria-plymouth-theme" \
    "${BRAND_DIR}/plymouth/novaria" \
    "/usr/share/plymouth/themes/novaria" \
    "Novaria Plymouth boot splash theme" \
    "plymouth (>= 0.9.5)"

# Calamares branding
build_package \
    "novaria-calamares-branding" \
    "${BRAND_DIR}/calamares/novaria" \
    "/usr/share/calamares/branding/novaria" \
    "Novaria Calamares installer branding" \
    "calamares (>= 3.2)"

# GRUB theme
build_package \
    "novaria-grub-theme" \
    "${BRAND_DIR}/grub/novaria" \
    "/usr/share/grub/themes/novaria" \
    "Novaria GRUB bootloader theme" \
    "grub-common (>= 2.06)"

# Wallpapers
build_package \
    "novaria-wallpapers" \
    "${BRAND_DIR}/wallpapers" \
    "/usr/share/wallpapers/novaria" \
    "Novaria OS wallpapers" \
    ""

# Design tokens
build_package \
    "novaria-design-tokens" \
    "${BRAND_DIR}/tokens" \
    "/usr/share/novaria" \
    "Novaria OS design tokens (CSS custom properties)" \
    ""

# Complete metapackage
echo "📦 Building metapackage novaria-branding..."
META_DIR="${BUILD_DIR}/novaria-branding"
META_DEBIAN="${META_DIR}/DEBIAN"
mkdir -p "${META_DEBIAN}"

cat > "${META_DEBIAN}/control" << EOF
Package: novaria-branding
Version: ${VERSION}
Section: metapackages
Priority: optional
Architecture: all
Depends: novaria-plasma-theme, novaria-sddm-theme, novaria-ksplash-theme, novaria-lockscreen-theme, novaria-plymouth-theme, novaria-calamares-branding, novaria-grub-theme, novaria-wallpapers, novaria-design-tokens
Maintainer: Novaria OS Team <team@novaria.example>
Description: Novaria OS complete branding metapackage
 Installs all Novaria OS branding components:
  - Plasma desktop theme
  - SDDM login theme
  - KSplash boot splash
  - Lock screen theme
  - Plymouth boot splash
  - Calamares installer branding
  - GRUB bootloader theme
  - Wallpapers
  - Design tokens
Homepage: https://novaria.example
EOF

fakeroot dpkg-deb --build "${META_DIR}" "${OUTPUT_DIR}/novaria-branding_${VERSION}_all.deb"
echo "   ✓ ${OUTPUT_DIR}/novaria-branding_${VERSION}_all.deb"

# Generate checksums
cd "${OUTPUT_DIR}"
sha256sum *.deb > SHA256SUMS_DEBS

echo
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  ✓ All .deb packages built successfully!                      ║"
echo "║  Output: ${OUTPUT_DIR}                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
ls -la "${OUTPUT_DIR}"/*.deb