#!/bin/bash
# Novaria OS Branding Installer
# Installs all themes system-wide (requires root)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BRAND_DIR="$(dirname "${SCRIPT_DIR}")"
PACKAGES_DIR="${BRAND_DIR}/packages"

if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root (use sudo)"
   exit 1
fi

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Novaria OS Branding Installer                               ║"
echo "║  Installing system-wide themes...                            ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo

# Check packages exist
if [[ ! -d "${PACKAGES_DIR}" ]]; then
    echo "❌ Packages not found. Run create-packages.sh first."
    exit 1
fi

# Install Plasma theme
echo "📦 Installing Plasma theme..."
tar --zstd -xf "${PACKAGES_DIR}/novaria-plasma-theme-1.0.0.tar.zst" -C /usr/share/plasma/desktoptheme/
kbuildsycoca6 --noincremental 2>/dev/null || true
echo "   ✓ Plasma theme installed"

# Install SDDM theme
echo "📦 Installing SDDM theme..."
tar --zstd -xf "${PACKAGES_DIR}/novaria-sddm-theme-1.0.0.tar.zst" -C /usr/share/sddm/themes/
echo "   ✓ SDDM theme installed"

# Configure SDDM
mkdir -p /etc/sddm.conf.d
cat > /etc/sddm.conf.d/novaria.conf << 'EOF'
[Theme]
Current=novaria
EOF
echo "   ✓ SDDM configured"

# Install KSplash theme
echo "📦 Installing KSplash theme..."
tar --zstd -xf "${PACKAGES_DIR}/novaria-ksplash-theme-1.0.0.tar.zst" -C /usr/share/plasma/look-and-feel/
echo "   ✓ KSplash theme installed"

# Install Lock Screen theme
echo "📦 Installing Lock Screen theme..."
tar --zstd -xf "${PACKAGES_DIR}/novaria-lockscreen-theme-1.0.0.tar.zst" -C /usr/share/plasma/lockscreen/
echo "   ✓ Lock Screen theme installed"

# Install Plymouth theme
echo "📦 Installing Plymouth theme..."
tar --zstd -xf "${PACKAGES_DIR}/novaria-plymouth-theme-1.0.0.tar.zst" -C /usr/share/plymouth/themes/
plymouth-set-default-theme -R novaria 2>/dev/null || update-initramfs -u
echo "   ✓ Plymouth theme installed"

# Install Calamares branding
echo "📦 Installing Calamares branding..."
tar --zstd -xf "${PACKAGES_DIR}/novaria-calamares-branding-1.0.0.tar.zst" -C /usr/share/calamares/branding/
echo "   ✓ Calamares branding installed"

# Install GRUB theme
echo "📦 Installing GRUB theme..."
tar --zstd -xf "${PACKAGES_DIR}/novaria-grub-theme-1.0.0.tar.zst" -C /usr/share/grub/themes/

# Configure GRUB
if [[ -f /etc/default/grub ]]; then
    sed -i 's/^GRUB_THEME=.*/GRUB_THEME="\/usr\/share\/grub\/themes\/novaria\/theme.txt"/' /etc/default/grub
    update-grub 2>/dev/null || grub-mkconfig -o /boot/grub/grub.cfg
    echo "   ✓ GRUB theme installed and configured"
else
    echo "   ⚠ GRUB config not found, manual configuration needed"
fi

# Install Wallpapers
echo "📦 Installing Wallpapers..."
tar --zstd -xf "${PACKAGES_DIR}/novaria-wallpapers-1.0.0.tar.zst" -C /usr/share/wallpapers/
echo "   ✓ Wallpapers installed"

# Install Design Tokens (for developers)
echo "📦 Installing Design Tokens..."
tar --zstd -xf "${PACKAGES_DIR}/novaria-design-tokens-1.0.0.tar.zst" -C /usr/share/novaria/
echo "   ✓ Design tokens installed"

echo
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  ✓ All Novaria OS themes installed successfully!             ║"
echo "║                                                              ║"
echo "║  To apply Plasma theme:                                      ║"
echo "║    System Settings → Appearance → Global Theme → Novaria    ║"
echo "║                                                              ║"
echo "║  To apply SDDM theme (auto-configured):                     ║"
echo "║    Reboot to see new login screen                           ║"
echo "║                                                              ║"
echo "║  To apply GRUB theme:                                        ║"
echo "║    Already configured, visible on next boot                 ║"
echo "╚══════════════════════════════════════════════════════════════╝"