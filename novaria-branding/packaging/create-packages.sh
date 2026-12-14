#!/bin/bash
# Novaria OS Branding Package Creator
# Creates installable packages for all themes

set -euo pipefail

BRAND_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT_DIR="${BRAND_DIR}/packages"
VERSION="1.0.0"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Novaria OS Branding Package Builder v${VERSION}                 ║"
echo "║  Minimal technical themes for Debian-based distribution      ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo

mkdir -p "${OUTPUT_DIR}"

# ============================================================================
# Plasma Desktop Theme
# ============================================================================
echo "📦 Building Plasma theme..."
PLASMA_SRC="${BRAND_DIR}/themes/novaria-plasma"
PLASMA_PKG="${OUTPUT_DIR}/novaria-plasma-theme-${VERSION}.tar.zst"

tar --zstd -cf "${PLASMA_PKG}" -C "${PLASMA_SRC}" .
echo "   ✓ ${PLASMA_PKG}"

# ============================================================================
# SDDM Theme
# ============================================================================
echo "📦 Building SDDM theme..."
SDDM_SRC="${BRAND_DIR}/sddm/novaria"
SDDM_PKG="${OUTPUT_DIR}/novaria-sddm-theme-${VERSION}.tar.zst"

tar --zstd -cf "${SDDM_PKG}" -C "${SDDM_SRC}" .
echo "   ✓ ${SDDM_PKG}"

# ============================================================================
# KSplash Theme
# ============================================================================
echo "📦 Building KSplash theme..."
SPLASH_SRC="${BRAND_DIR}/splash/novaria-splash"
SPLASH_PKG="${OUTPUT_DIR}/novaria-ksplash-theme-${VERSION}.tar.zst"

tar --zstd -cf "${SPLASH_PKG}" -C "${SPLASH_SRC}" .
echo "   ✓ ${SPLASH_PKG}"

# ============================================================================
# Lock Screen Theme
# ============================================================================
echo "📦 Building Lock Screen theme..."
LOCK_SRC="${BRAND_DIR}/lockscreen/novaria-lock"
LOCK_PKG="${OUTPUT_DIR}/novaria-lockscreen-theme-${VERSION}.tar.zst"

tar --zstd -cf "${LOCK_PKG}" -C "${LOCK_SRC}" .
echo "   ✓ ${LOCK_PKG}"

# ============================================================================
# Plymouth Theme
# ============================================================================
echo "📦 Building Plymouth theme..."
PLYMOUTH_SRC="${BRAND_DIR}/plymouth/novaria"
PLYMOUTH_PKG="${OUTPUT_DIR}/novaria-plymouth-theme-${VERSION}.tar.zst"

tar --zstd -cf "${PLYMOUTH_PKG}" -C "${PLYMOUTH_SRC}" .
echo "   ✓ ${PLYMOUTH_PKG}"

# ============================================================================
# Calamares Branding
# ============================================================================
echo "📦 Building Calamares branding..."
CALAMARES_SRC="${BRAND_DIR}/calamares/novaria"
CALAMARES_PKG="${OUTPUT_DIR}/novaria-calamares-branding-${VERSION}.tar.zst"

tar --zstd -cf "${CALAMARES_PKG}" -C "${CALAMARES_SRC}" .
echo "   ✓ ${CALAMARES_PKG}"

# ============================================================================
# GRUB Theme
# ============================================================================
echo "📦 Building GRUB theme..."
GRUB_SRC="${BRAND_DIR}/grub/novaria"
GRUB_PKG="${OUTPUT_DIR}/novaria-grub-theme-${VERSION}.tar.zst"

tar --zstd -cf "${GRUB_PKG}" -C "${GRUB_SRC}" .
echo "   ✓ ${GRUB_PKG}"

# ============================================================================
# Wallpapers Package
# ============================================================================
echo "📦 Building Wallpapers package..."
WALLPAPER_SRC="${BRAND_DIR}/wallpapers"
WALLPAPER_PKG="${OUTPUT_DIR}/novaria-wallpapers-${VERSION}.tar.zst"

tar --zstd -cf "${WALLPAPER_PKG}" -C "${WALLPAPER_SRC}" .
echo "   ✓ ${WALLPAPER_PKG}"

# ============================================================================
# Design Tokens Package
# ============================================================================
echo "📦 Building Design Tokens package..."
TOKENS_SRC="${BRAND_DIR}/tokens"
TOKENS_PKG="${OUTPUT_DIR}/novaria-design-tokens-${VERSION}.tar.zst"

tar --zstd -cf "${TOKENS_PKG}" -C "${TOKENS_SRC}" .
echo "   ✓ ${TOKENS_PKG}"

# ============================================================================
# Complete Bundle
# ============================================================================
echo "📦 Building Complete Bundle..."
BUNDLE_PKG="${OUTPUT_DIR}/novaria-branding-complete-${VERSION}.tar.zst"

tar --zstd -cf "${BUNDLE_PKG}" -C "${BRAND_DIR}" \
    themes/novaria-plasma \
    sddm/novaria \
    splash/novaria-splash \
    lockscreen/novaria-lock \
    plymouth/novaria \
    calamares/novaria \
    grub/novaria \
    wallpapers \
    tokens \
    logos

echo "   ✓ ${BUNDLE_PKG}"

# ============================================================================
# Generate SHA256 sums
# ============================================================================
echo
echo "🔐 Generating checksums..."
cd "${OUTPUT_DIR}"
sha256sum *.tar.zst > SHA256SUMS
cat SHA256SUMS

echo
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  ✓ All packages created successfully!                        ║"
echo "║  Output: ${OUTPUT_DIR}                          ║"
echo "╚══════════════════════════════════════════════════════════════╝"