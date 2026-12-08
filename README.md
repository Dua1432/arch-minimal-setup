# 🚀 Arch Linux Complete & Perfect Setup (KDE Plasma 6)

A fully automated, highly optimized setup script for a fresh **Arch Linux minimal installation**. This script transforms a barebones Arch install into a lightning-fast, ultra-cool, and production-ready **Complete KDE Plasma 6 (Wayland)** desktop. Unlike stripped-down minimal setups that miss core components, this script installs the full Plasma meta-group and Discover to ensure zero missing dependencies, no hanging system settings, and seamless theme/app downloads.

> **⚠️ USERNAME NOTE:** This script is configured for the username `huzidua`. If your username is different, edit the script and replace every `huzidua` with your actual username before running it.

> **⚠️ RUN AS NORMAL USER:** Do **NOT** run this script with `sudo bash`. The AUR helper (`yay`/`makepkg`) refuses to run as root. Run it as your regular user (`bash setup.sh`); the script calls `sudo` internally only where needed.

> **📶 CONNECT FIRST:** Connect to the internet (Wi-Fi/Ethernet) **before** running the script, so the automatic DNS step can apply to your saved connection.

---

## ✨ Key Features

- **🖥️ Complete KDE Plasma 6 (Wayland):** Installs the full `plasma` meta-group alongside `discover` and `packagekit-qt6`. This guarantees all core desktop components, system stats, power management, and the KDE App Store are present. No more "system busy" errors, missing backends, or failed theme downloads.
- **⚡ Ultimate Thermal Control:** Configures `auto-cpufreq` and masks `power-profiles-daemon` to avoid conflicts (tested ~38–40°C idle, 0 RPM fan on Intel i7). Turbo boost disabled to prevent thermal throttling.
- **🎵 Complete Audio Stack + Auto-Fix:** Full PipeWire setup (`pipewire`, `pipewire-pulse`, `pipewire-alsa`, `wireplumber`). Additionally installs `alsa-utils`, `sof-firmware`, `alsa-firmware`, then **automatically sets every playback channel to 100%, disables Auto-Mute, and saves the state permanently** (`alsactl store` + `alsa-restore.service`). No manual `alsamixer` needed.
- **🎬 Full Intel Hardware Acceleration:** Installs the complete archinstall-style Intel stack (`mesa`, `vulkan-intel`, `intel-media-driver`, `libva-intel-driver`, `libva-utils`). **MPV is pre-configured for GPU decoding** (`hwdec=auto`, `vo=gpu`) for smooth, cool playback.
- **🌐 Smart Networking:** Wi-Fi powersave disabled (prevents dropouts) **plus automatic DNS** (Cloudflare `1.1.1.1` + Google `8.8.8.8`, with IPv6 equivalents) applied to all real Wi-Fi/Ethernet connections.
- **⌨️ Triple Terminal Setup:**
  - **Alacritty & Kitty:** Pre-configured with matching 12.0 font, 160x45 size, and `Shift+C`/`Shift+V` copy/paste.
  - **Konsole:** Native KDE terminal included for deep system integration.
- **🛡️ Security & Stability:**
  - UFW firewall enabled (deny incoming, allow outgoing).
  - Bluetooth auto-connect enabled.
  - Sudo rights granted via a **validated drop-in** (`/etc/sudoers.d/` + `visudo -c`) instead of risky direct edits.
- **🧠 Safe & Idempotent:** Swap creation is re-run safe and **filesystem-aware (ext4 + Btrfs)**; CPU microcode is regenerated on GRUB systems; DNS only touches real network connections.
- **🧹 Auto-Cleanup:** Clears pacman cache and enables `fstrim.timer` for SSD health before rebooting.
- - **🎨 Yaru Icons:** Pre-configured with beautiful Yaru-dark icon theme across the entire Plasma desktop (Dolphin, panels, system settings, all apps). Theme remains Breeze for stability.

---

## 📦 Included Applications

A comprehensive suite of essential and native KDE applications:

- **Core KDE:** `plasma` (full meta-group), `discover`, `packagekit-qt6`, `kate`, `dolphin`, `konsole`, `gwenview`, `okular`, `partitionmanager`, `spectacle`, `plasma-systemmonitor`, `ark`, `kscreen`
- **Terminals:** `alacritty`, `kitty`
- **Browser & Chat:** `google-chrome` (AUR), `telegram-desktop`
- **Media & Audio:** `ffmpeg`, `mpv` (GPU-configured), `shotcut`, `audacity`, `gst-plugins-bad`, `gst-plugins-ugly`, `gst-libav`, `alsa-utils`, `sof-firmware`, `alsa-firmware`
- **Graphics:** `mesa`, `vulkan-intel`, `intel-media-driver`, `libva-intel-driver`, `libva-utils`
- **Utilities:** `git`, `curl`, `ufw`, `base-devel`, `intel-ucode`, `fuse2`, `gthumb`, `ffmpegthumbs`
- **Fonts & Icons:** `inter-font`, `ttf-jetbrains-mono-nerd`, `noto-fonts`, `noto-fonts-emoji`, `noto-fonts-cjk`, `ttf-dejavu`, `yaru-icons-theme` (AUR)
- **AUR:** `yay-bin`, `auto-cpufreq`, `google-chrome`

---

## 🚀 How to Use (Post-Installation)

1. Install Arch Linux using `archinstall` (choose the **Minimal** profile).
2. Boot into the TTY and log in with your username.
3. Connect to the internet (use `nmcli` or `nmtui` for Wi-Fi). **Required for the DNS step.**
4. Download and run the script **as your normal user** (see command below).
5. Enter your sudo password when prompted. The script takes ~15–25 minutes and reboots automatically.
6. On reboot, select **"Plasma (Wayland)"** at the SDDM login screen.

---

## ⚡ Quick Run Command

Copy and paste this single line in your Arch TTY (as your **regular user**, not root):

```bash
curl -fsSL https://raw.githubusercontent.com/Dua1432/arch-minimal-setup/refs/heads/main/arch-minimal-setup.sh -o setup.sh && bash setup.sh
```

> **⚠️ Important:** Run `bash setup.sh` (NOT `sudo bash setup.sh`). The script uses `sudo` internally where needed. Running it as root will break `makepkg` (yay install) and user-level configs.

---

## 📝 Customization Notes

- **Username:** The script targets the user `huzidua` for group permissions and config paths (`~/.config/`). If you use a different username, replace `huzidua` in `setup.sh` before running.
- **Terminal Copy/Paste Shortcuts:** Both **Alacritty** (`~/.config/alacritty/alacritty.toml`) and **Kitty** (`~/.config/kitty/kitty.conf`) are configured to use `Shift + C` for Copy and `Shift + V` for Paste. If you prefer standard `Ctrl + Shift + C/V` shortcuts, simply edit those two config files after installation.
- **CPU Turbo:** `auto-cpufreq` sets `turbo = never` on both battery and charger to keep temperatures low. You can change `turbo = auto` under `[charger]` in `/etc/auto-cpufreq.conf` if you want maximum boost clocks while plugged in.
- **Global Themes:** With `discover` and `packagekit-qt6` installed, you can now seamlessly download and apply Global Themes, Icons, and Cursors directly from **System Settings → Get New Globals** without any backend errors.

---

## ⚠️ Disclaimer

This script is designed for a **fresh, minimal Arch Linux installation**. Running it on an existing, heavily customized system may cause conflicts. Always review the script before executing. Use at your own risk.

Crafted with ❤️ for the Arch Linux community.
