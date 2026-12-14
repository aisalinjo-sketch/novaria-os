#!/bin/bash
# Novaria OS post-installation script
# Runs after Calamares installation completes

set -e

echo ">>> Running Novaria OS post-install configuration..."

# Update initramfs
update-initramfs -u -k all

# Update GRUB
update-grub

# Set default theme
plymouth-set-default-theme -R novaria 2>/dev/null || true

# Enable services
systemctl enable sddm 2>/dev/null || true
systemctl enable NetworkManager 2>/dev/null || true
systemctl enable bluetooth 2>/dev/null || true
systemctl enable cups 2>/dev/null || true
systemctl enable fstrim.timer 2>/dev/null || true
systemctl enable fwupd 2>/dev/null || true
systemctl enable thermald 2>/dev/null || true
systemctl enable tlp 2>/dev/null || true

# Disable live-specific services
systemctl disable live-config 2>/dev/null || true
systemctl disable live-tools 2>/dev/null || true

# Remove live user if exists
if id "live" &>/dev/null; then
    userdel -r live 2>/dev/null || true
fi

# Clean up live configs
rm -f /etc/sddm.conf.d/autologin.conf 2>/dev/null || true
rm -f /etc/live/config.conf 2>/dev/null || true

# Regenerate font cache
fc-cache -f -v 2>/dev/null || true

# Update desktop database
update-desktop-database 2>/dev/null || true

# Update mime database
update-mime-database /usr/share/mime 2>/dev/null || true

# Set up flatpak
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true

# Update firmware
fwupdmgr refresh 2>/dev/null || true
fwupdmgr update --no-reboot 2>/dev/null || true

echo ">>> Post-install configuration complete"