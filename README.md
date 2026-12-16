# Novaria OS

<p align="center">
  <img src="https://img.shields.io/badge/base-Debian%2013%20(Trixie)-A81D33?style=for-the-badge&logo=debian&logoColor=white" alt="Debian Base">
  <img src="https://img.shields.io/badge/desktop-KDE%20Plasma%206-1B7FE0?style=for-the-badge&logo=kde&logoColor=white" alt="KDE Plasma">
  <img src="https://img.shields.io/badge/arch-amd64-00D4FF?style=for-the-badge" alt="Architecture">
  <img src="https://img.shields.io/badge/license-GPL--3.0-or-later-00D4FF?style=for-the-badge" alt="License">
</p>

<p align="center">
  <strong>A Debian-based distribution refined for developers.</strong><br>
  Clean typography. Sharp edges. One accent color. Terminal-first mindset.
</p>

---

## Why Novaria?

Most Linux distros choose: **bloat** or **bare bones**. Novaria chooses **craft**.

| What you get | What you don't |
|--------------|----------------|
| KDE Plasma 6 tuned for developers | No snap, no flatpak, no telemetry |
| 50+ dev tools pre-installed | No corporate branding, no ads |
| Boot-to-desktop in ~15 seconds | No forced online accounts |
| Dark-first, high-contrast UI | No rounded-corner fever dream |
| Debian stability, rolling freshness | No dependency hell |

**The philosophy**: *Debian refined for developers.* Strip away the noise. Keep only what matters.

---

## Quick Start

```bash
# 1. Download the latest ISO
# (GitHub Releases → novaria-os-YYYYMMDD-amd64.iso)

# 2. Verify checksum
sha256sum -c novaria-os-YYYYMMDD-amd64.iso.sha256

# 3. Write to USB (replace /dev/sdX!)
sudo dd if=novaria-os-YYYYMMDD-amd64.iso of=/dev/sdX bs=4M status=progress conv=fsync

# 4. Boot. That's it.
```

**Live user**: `live` (no password, auto-login, passwordless sudo)

---

## What's Inside

### Developer Toolchain (Pre-installed)

<details>
<summary><strong>Version Control & Code</strong></summary>

| Tool | Purpose |
|------|---------|
| `git`, `gh`, `glab`, `tig` | Git + GitHub/GitLab CLI + TUI |
| `code`, `nvim`, `kate`, `micro` | VS Code, Neovim, Kate, Micro |
| `zsh` + `starship`, `tmux`, `konsole` | Modern shell, prompt, multiplexer, terminal |
</details>

<details>
<summary><strong>Languages & Runtimes</strong></summary>

| Language | Version | Extras |
|----------|---------|--------|
| Python | 3.12 | pipx, uv, poetry, pipenv |
| Node.js | 20 LTS | pnpm, bun, fnm |
| Go | 1.22 | gopls, air |
| Rust | 1.78+ | rust-analyzer, cargo-nextest |
| Java | 21 LTS | Maven, Gradle, SDKMAN |
| .NET | 8 LTS | dotnet-ef, ASP.NET |
</details>

<details>
<summary><strong>Containers & Cloud</strong></summary>

`docker`, `podman`, `buildah`, `kind`, `kubectl`, `helm`, `k9s`, `stern`, `ctop`, `dive`
</details>

<details>
<summary><strong>Databases & Data</strong></summary>

`postgresql-16`, `redis`, `sqlite3`, `pgcli`, `mycli`, `duckdb`, `sqlite-utils`
</details>

<details>
<summary><strong>Virtualization & Systems</strong></summary>

`qemu-kvm`, `libvirt`, `virt-manager`, `vagrant`, `packer`, `ansible`, `terraform`, `proxmox-cli`
</details>

<details>
<summary><strong>CLI Power Tools</strong></summary>

`fzf`, `ripgrep`, `fd`, `bat`, `eza`, `btop`, `delta`, `zoxide`, `lazygit`, `lazydocker`, `httpie`, `jq`, `yq`, `xh`, `tealdeer`, `atuin`, `direnv`, `just`, `task`, `mise`
</details>

---

## The Look

### Design System

| Element | Choice | Rationale |
|---------|--------|-----------|
| **Primary Font** | JetBrains Mono | Code-first, readable at 11px, ligatures |
| **UI Font** | IBM Plex Sans | Technical, neutral, excellent hinting |
| **Display Font** | IBM Plex Mono | Sharp headlines, terminal aesthetic |
| **Accent** | Cyan `#00D4FF` | High contrast, color-blind safe |
| **Heritage** | Debian Red `#D70A53` | ≤10% opacity, subtle nods only |
| **Radius** | 4–6px max | Sharp, precise, no "friendly" rounding |
| **Motion** | Respects `prefers-reduced-motion` | Accessibility first |

**Themes included**: Plasma, SDDM, Plymouth, GRUB, KSplash, Calamares, Lockscreen — all consistent, all sharp.

---

## Build Your Own ISO

### Prerequisites (Linux host)
```bash
sudo apt update && sudo apt install -y live-build live-boot live-config \
    dpkg-dev fakeroot qemu-system-x86_64 docker.io
```

### Build Steps
```bash
git clone https://github.com/aisalinjo-sketch/novaria-os.git
cd novaria-os

# 1. Build branding packages
cd novaria-branding
chmod +x packaging/create-debs.sh
./packaging/create-debs.sh

# 2. Build ISO (15-30 min, requires root)
cd ../novaria-livebuild
chmod +x build.sh
sudo ./build.sh

# 3. Output
ls -lh ../novaria-iso-output/
# novaria-os-20251216-amd64.iso
# novaria-os-20251216-amd64.iso.sha256
```

### Build in Docker (macOS / non-Debian hosts)
```bash
cd novaria-livebuild
docker build -t novaria-builder .
docker run --rm --privileged \
  -v "$(pwd)/../novaria-iso-output:/workspace/novaria-iso-output" \
  -v "$(pwd):/workspace" \
  novaria-builder bash -c "cd /workspace && sudo ./build.sh"
```

---

## Project Structure

```
novaria-os/
├── novaria-branding/          # Complete branding system
│   ├── logos/                 # 5 logo concepts (SVG)
│   ├── tokens/                # CSS design tokens
│   ├── wallpapers/            # 4 × 4K SVG wallpapers
│   ├── themes/novaria-plasma/ # Plasma desktop theme
│   ├── sddm/novaria/          # Login screen
│   ├── splash/novaria-splash/ # Boot splash
│   ├── lockscreen/novaria-lock/
│   ├── plymouth/novaria/      # Early boot
│   ├── calamares/novaria/     # Installer branding
│   ├── grub/novaria/          # Bootloader theme
│   └── packaging/             # .deb + .tar.zst builders
│
├── novaria-livebuild/         # live-build configuration
│   ├── config/
│   │   ├── package-lists/     # Package selections
│   │   ├── hooks/             # Build customization
│   │   └── archives/          # APT sources
│   ├── build.sh               # Main build script
│   └── Dockerfile             # Containerized build
│
└── .agents/skills/            # Frontend design skill (tasteskill)
```

---

## Customize

### Add/Remove Packages
Edit `novaria-livebuild/config/package-lists/`:
- `novaria.list.chroot` — Base system
- `plasma.list.chroot` — KDE Plasma
- `apps.list.chroot` — Developer apps
- `branding.list.chroot` — Novaria themes

### Modify Branding
Replace assets in `novaria-branding/` → rebuild packages → rebuild ISO.

### Hook Into Build
Add scripts to `novaria-livebuild/config/hooks/`:
- `chroot/` — Runs during package install
- `live/` — Runs on live boot

---

## Test Without Hardware

```bash
# Quick boot test
qemu-system-x86_64 -m 4G -cpu host -enable-kvm \
    -cdrom novaria-iso-output/novaria-os-YYYYMMDD-amd64.iso

# With persistent disk
qemu-img create -f qcow2 novaria.qcow2 50G
qemu-system-x86_64 -m 8G -cpu host -enable-kvm \
    -drive file=novaria.qcow2,format=qcow2 \
    -cdrom novaria-iso-output/novaria-os-YYYYMMDD-amd64.iso
```

---

## Roadmap

- [ ] ARM64 build support
- [ ] OSTree-based immutable variant
- [ ] Nix package manager integration
- [ ] Automated nightly builds via GitHub Actions
- [ ] Hardware enablement kernels (Surface, Framework, Apple Silicon)
- [ ] Offline documentation browser

---

## Contributing

1. Fork the repo
2. Follow the design system: **sharp corners, mono typography, cyan accent only**
3. Test in: Plasma (X11/Wayland), SDDM, Plymouth, GRUB, Calamares
4. Submit PR with screenshots at 1440p, 1080p, 4K

**Areas welcome**: package curation, branding polish, build optimization, documentation, hardware testing.

---

## License

**GPL-3.0-or-later** — Same as Debian, Plasma, SDDM, Plymouth, Calamares, GRUB, live-build, and all included components.

```
Novaria OS
Copyright (C) 2025 Novaria OS Team

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.
```

---

## Links

- **Issues**: [GitHub Issues](https://github.com/aisalinjo-sketch/novaria-os/issues)
- **Discussions**: [GitHub Discussions](https://github.com/aisalinjo-sketch/novaria-os/discussions)
- **Website**: https://novaria.example
- **Email**: team@novaria.example

---

<p align="center">
  <strong>Built with precision for developers who appreciate the terminal aesthetic.</strong><br>
  <sub>★ Star this repo if you believe Linux can be beautiful <em>and</em> functional.</sub>
</p>