# Novaria OS Live-Build Configuration

Build a bootable Novaria OS ISO with Debian 13 (Trixie) + KDE Plasma + full Novaria branding.

## 📋 Prerequisites

```bash
# On Debian/Ubuntu host
sudo apt update && sudo apt install -y live-build live-boot live-config \
    dpkg-dev fakeroot qemu-system-x86_64
```

## 🏗️ Build Process

### 1. Build branding .deb packages
```bash
cd ../novaria-branding
chmod +x packaging/create-debs.sh
./packaging/create-debs.sh
```
This creates `.deb` packages in `novaria-branding/packages/`

### 2. Build the ISO
```bash
cd ../novaria-livebuild
chmod +x build.sh
sudo ./build.sh
```

The build takes **15-30 minutes** and produces:
- `novaria-iso-output/novaria-os-YYYYMMDD-amd64.iso` (bootable ISO)
- `novaria-iso-output/novaria-os-YYYYMMDD-amd64.iso.sha256` (checksum)

## 📦 What's Included

| Component | Version |
|-----------|---------|
| Base | Debian 13 (Trixie) |
| Desktop | KDE Plasma 6 (Wayland + X11) |
| Kernel | Linux 6.8+ |
| Installer | Calamares 3.3+ |
| Bootloader | GRUB 2.12+ (UEFI + BIOS) |
| Boot Splash | Plymouth + Novaria theme |
| Login | SDDM + Novaria theme |
| Display | Wayland (default) + X11 fallback |

### Developer Tools Pre-installed
- **Version control**: git, gh, glab, tig
- **Editors**: VS Code, Neovim, Kate, Micro
- **Terminal**: zsh + Starship, tmux, Konsole
- **Languages**: Python 3.12, Node.js 20, Go 1.22, Rust, Java 21, .NET 8
- **Containers**: Docker, Podman, Buildah, Kind, kubectl, Helm
- **Databases**: PostgreSQL 16, Redis, SQLite
- **Virtualization**: QEMU/KVM, libvirt, virt-manager
- **Utilities**: fzf, ripgrep, fd, bat, eza, btop, delta

## 🖥️ Boot Menu Options

| Option | Description |
|--------|-------------|
| **Novaria OS (Live)** | Boot live desktop |
| **Novaria OS (Live - Safe Mode)** | Boot with minimal drivers |
| **Novaria OS (Install)** | Launch Calamares installer |
| **Advanced → Text Mode** | Boot to TTY |
| **Advanced → Debug** | Verbose boot logging |
| **Memory Test** | memtest86+ |

## 💾 Installation

### Live USB
```bash
# Identify USB device (BE CAREFUL!)
lsblk

# Write ISO (replace /dev/sdX with your USB device)
sudo dd if=novaria-os-YYYYMMDD-amd64.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

### Virtual Machine (QEMU)
```bash
# Quick test
qemu-system-x86_64 -m 4G -cpu host -enable-kvm \
    -cdrom novaria-os-YYYYMMDD-amd64.iso

# With persistent storage
qemu-img create -f qcow2 novaria.qcow2 50G
qemu-system-x86_64 -m 8G -cpu host -enable-kvm \
    -drive file=novaria.qcow2,format=qcow2 \
    -cdrom novaria-os-YYYYMMDD-amd64.iso
```

### VirtualBox/VMware
- Create new VM → Linux / Debian 12 (64-bit)
- 4GB+ RAM, 2+ CPU cores
- Attach ISO as optical drive
- Enable EFI for UEFI boot

## 🔧 Customization

### Modify package lists
Edit files in `config/package-lists/`:
- `novaria.list.chroot` - Base system
- `plasma.list.chroot` - KDE Plasma
- `apps.list.chroot` - Developer apps
- `branding.list.chroot` - Novaria themes

### Modify live configuration
Edit hooks in `config/hooks/`:
- `chroot/` - Runs in chroot (package install, config)
- `live/` - Runs on live system (ISO boot config)

### Branding
Replace assets in `../novaria-branding/` and rebuild:
1. Run `../novaria-branding/packaging/create-debs.sh`
2. Re-run `sudo ./build.sh`

## 📁 Output Structure

```
novaria-iso-output/
├── novaria-os-20251211-amd64.iso          # Bootable ISO
├── novaria-os-20251211-amd64.iso.sha256   # SHA256 checksum
└── build.log                               # Build log
```

## 🐛 Troubleshooting

### Build fails with "apt" errors
```bash
# Clean and retry
sudo lb clean --all
sudo ./build.sh
```

### ISO won't boot (UEFI)
- Ensure host has UEFI firmware
- Disable Secure Boot in BIOS
- Use `dd` not Rufus/Etcher for USB write

### Live user password
- Username: `live`
- Password: *(none - auto-login enabled)*
- sudo: passwordless

### Calamares installer not showing
- Boot "Novaria OS (Install)" from GRUB menu
- Or run `calamares -d` from live desktop

## 📝 License

GPL-3.0-or-later — Same as Debian, live-build, and all included components.

---

*Built with live-build for developers who want a Debian-based distro that just works.*