# Novaria OS Branding System

**Minimal, technical, developer-focused branding for a Debian-based distribution.**

> "Debian refined for developers" — Novaria OS strips away the noise, keeping only what matters: clean typography, sharp edges, one accent color, and a terminal-first mindset.

---

## 🎨 Design Philosophy

| Principle | Implementation |
|-----------|----------------|
| **Minimal** | No gradients, no shadows, no rounded corners beyond 4-6px. Pure function. |
| **Technical** | Monospace typography (JetBrains Mono), terminal-inspired UI, corner brackets as signature element. |
| **Developer-first** | High contrast, readable at small sizes, works in TTY and HiDPI. |
| **Debian heritage** | Subtle Debian red (#D70A53) nods throughout — swirl motif, accent touches. |
| **Dark-first** | Optimized for dark environments; light mode as secondary. |

---

## 🎯 Color Palette

| Role | Dark | Light | Usage |
|------|------|-------|-------|
| **Background Deep** | `#0A0A0A` | `#F5F5F5` | Base layer |
| **Background** | `#0D0D0D` | `#FFFFFF` | Primary surfaces |
| **Background Elevated** | `#141414` | `#FAFAFA` | Cards, panels |
| **Border** | `#1F1F1F` | `#E0E0E0` | Dividers |
| **Text Primary** | `#E8E8E8` | `#1A1A1A` | Main content |
| **Text Muted** | `#888888` | `#666666` | Secondary |
| **Text Subtle** | `#555555` | `#999999` | Placeholders |
| **Accent (Cyan)** | `#00D4FF` | `#0099CC` | **Primary actions, focus, links** |
| **Debian Red** | `#D70A53` | `#D70A53` | Heritage nods only |
| **Success** | `#00CC66` | `#00AA55` | Positive states |
| **Warning** | `#FFB800` | `#CC9200` | Caution |
| **Error** | `#FF4444` | `#CC0000` | Destructive |

> **Rule**: Cyan is the *only* bright accent. Debian red appears only as subtle heritage references (≤10% opacity).

---

## 🔤 Typography

| Purpose | Font | Weights | Size Scale |
|---------|------|---------|------------|
| **Monospace / Code / UI Labels** | JetBrains Mono | 400, 500, 600 | 11px – 28px |
| **UI / Body / Long text** | IBM Plex Sans | 400, 500, 600 | 13px – 22px |
| **Display / Headlines** | IBM Plex Mono | 500, 600 | 24px – 48px |

**Base**: 16px (1rem) | **Line height**: 1.5 (UI), 1.7 (code) | **Letter spacing**: +0.05em (mono), +0.1em (display caps)

---

## 📦 Included Themes

| Theme | Location | Install Target |
|-------|----------|----------------|
| **Plasma Desktop** | `themes/novaria-plasma/` | `/usr/share/plasma/desktoptheme/` |
| **SDDM Login** | `sddm/novaria/` | `/usr/share/sddm/themes/` |
| **KSplash (Boot)** | `splash/novaria-splash/` | `/usr/share/plasma/look-and-feel/` |
| **Lock Screen** | `lockscreen/novaria-lock/` | `/usr/share/plasma/lockscreen/` |
| **Plymouth** | `plymouth/novaria/` | `/usr/share/plymouth/themes/` |
| **Calamares Installer** | `calamares/novaria/` | `/usr/share/calamares/branding/` |
| **GRUB Bootloader** | `grub/novaria/` | `/usr/share/grub/themes/` |

---

## 🖼️ Wallpapers (4 variants)

| File | Description |
|------|-------------|
| `01-dark.svg` | Default — subtle grid, horizontal accent lines, corner brackets |
| `02-light.svg` | Light mode — clean, high contrast, same structure |
| `03-accent.svg` | Cyan glow — central nova burst, scanline texture |
| `04-abstract.svg` | Geometric — diagonal composition, orbital nodes |

All wallpapers: **3840×2160 (4K)**, vector SVG, scale to any resolution.

---

## 🏷️ Logo System

```
logos/
├── concept-1-primary.svg      # Nova burst mark (primary)
├── concept-2-terminal.svg     # Terminal cursor block
├── concept-3-geometric.svg    # Orbital "N" construction
├── concept-4-wordmark.svg     # Custom technical wordmark
└── concept-5-lockup.svg       # Mark + wordmark horizontal
```

**Primary mark**: 8-ray nova burst (cyan) + 8 rotated rays (Debian red, subtle) + central core. Represents "Nova" (new star) + Debian heritage.

---

## 🛠️ Installation

### Quick Install (All Themes)
```bash
cd packaging
sudo ./install-all.sh
```

### Manual Install (Individual)
```bash
# Plasma
tar --zstd -xf novaria-plasma-theme-1.0.0.tar.zst -C /usr/share/plasma/desktoptheme/
kbuildsycoca6

# SDDM
tar --zstd -xf novaria-sddm-theme-1.0.0.tar.zst -C /usr/share/sddm/themes/
echo -e '[Theme]\nCurrent=novaria' | sudo tee /etc/sddm.conf.d/novaria.conf

# Plymouth
tar --zstd -xf novaria-plymouth-theme-1.0.0.tar.zst -C /usr/share/plymouth/themes/
plymouth-set-default-theme -R novaria

# GRUB
tar --zstd -xf novaria-grub-theme-1.0.0.tar.zst -C /usr/share/grub/themes/
sed -i 's|^GRUB_THEME=.*|GRUB_THEME="/usr/share/grub/themes/novaria/theme.txt"|' /etc/default/grub
update-grub
```

### Create Packages
```bash
cd packaging
./create-packages.sh
```

Output: `packages/*.tar.zst` + `SHA256SUMS`

---

## 📁 Directory Structure

```
novaria-branding/
├── logos/                    # Logo concepts (5 variants)
├── tokens/
│   └── novaria-tokens.css    # Design tokens (CSS custom properties)
├── wallpapers/               # 4 SVG wallpapers (4K)
├── themes/
│   └── novaria-plasma/       # Plasma desktop theme
│       ├── colors/Novaria.colors
│       ├── metadata.desktop
│       └── widgets/          # panel, taskmanager, systemtray, tooltip, calendar, notifications
├── sddm/
│   └── novaria/              # SDDM login theme
│       ├── main.qml
│       ├── theme.conf
│       └── assets/
├── splash/
│   └── novaria-splash/       # KSplash boot splash
├── lockscreen/
│   └── novaria-lock/         # Plasma lock screen
├── plymouth/
│   └── novaria/              # Plymouth boot splash
│       ├── novaria.plymouth
│       ├── novaria.script
│       └── *.svg assets
├── calamares/
│   └── novaria/              # Calamares installer branding
│       └── branding/
├── grub/
│   └── novaria/              # GRUB bootloader theme
│       ├── theme.txt
│       ├── background.svg
│       └── *.png assets (9-slice)
└── packaging/
    ├── create-packages.sh    # Build all .tar.zst packages
    └── install-all.sh        # System-wide installer
```

---

## 🔧 Design Tokens Usage

The `tokens/novaria-tokens.css` provides CSS custom properties for web/apps:

```css
@import '/usr/share/novaria/novaria-tokens.css';

.my-component {
  background: var(--color-bg-elevated);
  border: 1px solid var(--color-border);
  color: var(--color-text);
  border-radius: var(--radius-md);
  font-family: var(--font-mono);
  transition: all var(--duration-fast) var(--ease-out);
}

.my-component:focus {
  box-shadow: var(--shadow-focus);
}

.my-button {
  background: var(--color-accent-primary);
  color: var(--color-text-inverse);
}

.my-button:hover {
  background: var(--color-accent-hover);
}
```

Utility classes also included: `.novaria-bg`, `.novaria-text`, `.novaria-radius-md`, etc.

---

## ♿ Accessibility

- **High contrast mode**: `@media (prefers-contrast: more)` overrides
- **Reduced motion**: `@media (prefers-reduced-motion: reduce)` disables animations
- **Color blindness**: Cyan/red heritage combo tested for deuteranopia/protanopia
- **Scalable**: All SVGs, rem-based tokens, no fixed pixel layouts

---

## 📜 License

**GPL-3.0-or-later** — Same as Debian, Plasma, SDDM, Plymouth, Calamares, GRUB.

```
Novaria OS Branding System
Copyright (C) 2025 Novaria OS Team

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.
```

---

## 🤝 Contributing

1. Fork the branding repo
2. Follow the design system: **sharp corners, mono typography, cyan accent only**
3. Test in: Plasma (X11/Wayland), SDDM, Plymouth, GRUB, Calamares
4. Submit PR with screenshots at 1440p, 1080p, 4K

---

## 📞 Contact

- **Website**: https://novaria.example
- **Email**: team@novaria.example
- **Git**: https://github.example/novaria/branding

---

*Built with precision for developers who appreciate the terminal aesthetic.*