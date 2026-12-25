#!/bin/bash
echo "==========================================="
echo " Jani's Arch Linux Minimal & Perfect Setup"
echo " FULL KDE Plasma Edition ( COMPLETE PLASMA 6 )"
echo "==========================================="
# 0. Cache sudo password (prevents hanging during AUR builds)
sudo -v
# Keep sudo alive in the background until the script exits
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
# 0.1 Ensure the wheel group has sudo rights (safe drop-in, syntax-validated)
echo '%wheel ALL=(ALL:ALL) ALL' | sudo tee /etc/sudoers.d/10-wheel >/dev/null
sudo chmod 440 /etc/sudoers.d/10-wheel
sudo visudo -c
# 1. Full system update
sudo pacman -Syu --noconfirm
# 2. Add user to the wheel group
sudo usermod -aG wheel huzidua
# 2.5 Permanent IgnorePkg for debloated packages (Lock them BEFORE installation starts)
sudo sed -i 's/^#*IgnorePkg.*/IgnorePkg = baloo discover kdeconnect plasma-bigscreen/' /etc/pacman.conf
# 3. FULL KDE Plasma 6 + core apps + Wayland portals + fuse2 + nano
#    plasma group = complete desktop; discover + packagekit-qt6 = KDE app store
#    (fixes theme/wallpaper downloads and missing-component hangs)
sudo pacman -S --needed --noconfirm $(pacman -Sgq plasma | grep -vE '^(plasma-bigscreen|baloo|discover|kdeconnect)$') plasma-desktop plasma-workspace kwin sddm kate dolphin konsole gwenview okular partitionmanager xdg-desktop-portal xdg-desktop-portal-kde pipewire pipewire-pulse pipewire-alsa wireplumber networkmanager plasma-nm plasma-pa breeze alacritty kitty blueman bluez bluez-utils git curl intel-ucode ufw base-devel fuse2 nano
# Enable core services
sudo systemctl enable sddm
sudo mkdir -p /etc/sddm.conf.d && echo -e "[Theme]\nCurrent=breeze" | sudo tee /etc/sddm.conf.d/theme.conf
sudo systemctl enable --now NetworkManager bluetooth
# 3.5 Disable power-profiles-daemon BEFORE auto-cpufreq (they conflict)
sudo systemctl stop power-profiles-daemon 2>/dev/null || true
sudo systemctl mask power-profiles-daemon 2>/dev/null || true
# 4. Firewall: permanent ON
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw --force enable
sudo systemctl enable --now ufw
sudo pacman -S --needed --noconfirm gufw
# 5. AUR helper (yay) + auto-cpufreq + Google Chrome
rm -rf yay-bin
git clone https://aur.archlinux.org/yay-bin.git
cd yay-bin
makepkg -si --noconfirm
cd ..
rm -rf yay-bin
# CPU temperature / power management
yay -S --needed --noconfirm auto-cpufreq
# Google Chrome (official stable, from AUR) + WebCatalog
yay -S --needed --noconfirm google-chrome webcatalog-bin
# 5.5 Chrome flags (single source: menu + terminal dono par apply) & auto-cpufreq
mkdir -p /home/huzidua/.config
cat << 'EOF' > /home/huzidua/.config/chrome-flags.conf
--enable-features=Glic,GlicSidePanel,GeminiInChrome,VaapiVideoEncoder,VaapiIgnoreDriverChecks
--enable-gpu-rasterization
--enable-zero-copy
--ignore-gpu-blocklist
--ozone-platform-hint=auto
EOF
sudo chown huzidua:huzidua /home/huzidua/.config/chrome-flags.conf

sudo tee /etc/auto-cpufreq.conf << 'EOF'
[battery]
governor = powersave
energy_performance_preference = power
turbo = never
[charger]
governor = powersave
energy_performance_preference = balance_performance
turbo = never
EOF
sudo systemctl enable --now auto-cpufreq
# 6. Bluetooth auto-connect fix
sudo sed -i 's/^#\?AutoEnable=.*/AutoEnable=true/' /etc/bluetooth/main.conf
sudo systemctl restart bluetooth
# 7. Alacritty config (preferred terminal for TTS / OpenCode)
mkdir -p /home/huzidua/.config/alacritty
cat << 'EOF' > /home/huzidua/.config/alacritty/alacritty.toml
[[keyboard.bindings]]
key = "C"
mods = "Shift"
action = "Copy"
[[keyboard.bindings]]
key = "V"
mods = "Shift"
action = "Paste"
[font]
size = 12.0
[font.normal]
family = "JetBrainsMono Nerd Font"
[window]
dimensions = { columns = 160, lines = 45 }
EOF
sudo chown -R huzidua:huzidua /home/huzidua/.config/alacritty
# 7.5 Kitty config (same size, font and Shift+C/V shortcuts as Alacritty)
mkdir -p /home/huzidua/.config/kitty
cat << 'EOF' > /home/huzidua/.config/kitty/kitty.conf
font_size 12.0
font_family JetBrainsMono Nerd Font
modify_font cell_height 115%
initial_window_width 160c
initial_window_height 45c
repaint_delay 4
input_delay 1
sync_to_monitor yes
scrollback_lines 20000
scrollback_pager_history_size 50
map shift+c copy_to_clipboard
map shift+v paste_from_clipboard
copy_on_select yes
detect_urls yes
open_url_with default
enable_audio_bell no
linux_display_server auto
EOF
sudo chown -R huzidua:huzidua /home/huzidua/.config/kitty
# 8. Intel graphics drivers + hardware acceleration (archinstall-style)
sudo pacman -S --needed --noconfirm mesa vulkan-intel intel-media-driver libva-intel-driver libva-utils
# 8.5 Omaview: Qt6 media player with hardware acceleration
sudo pacman -S --needed --noconfirm git base-devel cmake wayland-protocols \
qt6-base qt6-declarative qt6-multimedia qt6-multimedia-ffmpeg \
qt6-svg qt6-wayland qt6-imageformats kimageformats \
ffmpeg wl-clipboard pipewire wireplumber xdg-desktop-portal

# Clone, build, and install Omaview into ~/.local
cd /tmp
rm -rf omaview
git clone https://github.com/omacom/omaview.git
cd omaview
./bin/build
cmake --install build --prefix "$HOME/.local"
cd ~

# Add ~/.local/bin to PATH (bashrc + environment.d for Wayland)
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
mkdir -p "$HOME/.config/environment.d"
echo 'PATH=$HOME/.local/bin:$PATH' > "$HOME/.config/environment.d/path.conf"

# Refresh KDE desktop menu & cleanup build files
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
rm -rf /tmp/omaview
# 8.6 Microcode + permanent deep sleep (S3) — fixes lid-close suspend fail / heat
if [ -d /boot/grub ]; then
  # GRUB systems
  grep -q 'mem_sleep_default=deep' /etc/default/grub || sudo sed -i 's/^\(GRUB_CMDLINE_LINUX_DEFAULT="[^"]*\)"/\1 mem_sleep_default=deep"/' /etc/default/grub
  sudo grub-mkconfig -o /boot/grub/grub.cfg
elif [ -d /boot/loader/entries ]; then
  # systemd-boot systems (archinstall default — tumhara laptop)
  sudo bash -c 'sed -i "/^options/{/mem_sleep_default/!s/$/ mem_sleep_default=deep/}" /boot/loader/entries/*.conf'
fi
# 9. Media codecs + latest Python (for TTS) + Telegram
sudo pacman -S --needed --noconfirm python python-pip ffmpeg gst-plugins-bad gst-plugins-ugly gst-libav telegram-desktop
# 9.4 Shotcut + Audacity (VA-API drivers already installed in Step 8)
sudo pacman -S --needed --noconfirm shotcut audacity
# 9.5 KDE utilities: screenshot, monitor, archive, image viewer, thumbnails, display
sudo pacman -S --needed --noconfirm spectacle plasma-systemmonitor ark gthumb ffmpegthumbs kscreen
# 9.6 Audio: auto 100% volume + Auto-Mute OFF + permanent save (no manual alsamixer)
sudo pacman -S --needed --noconfirm alsa-utils sof-firmware alsa-firmware
# Loop every sound card so the correct analog device is always configured
for card in /proc/asound/card[0-9]*; do
idx=${card##*card}
for ctrl in Master Headphone Speaker PCM Front; do
amixer -c "$idx" sset "$ctrl" 100% unmute 2>/dev/null || true
done
amixer -c "$idx" sset 'Auto-Mute Mode' 'Disabled' 2>/dev/null || true
done
sudo alsactl store
sudo systemctl enable alsa-restore.service 2>/dev/null || true
# 9.65 Realtime audio scheduling (rtkit) + Wi-Fi regulatory db (boot warnings fix)
sudo pacman -S --needed --noconfirm rtkit wireless-regdb
# 9.7 GTK window buttons + Breeze theme + FONTS (fallback/emoji/CJK)
sudo pacman -S --needed --noconfirm kde-gtk-config breeze-gtk noto-fonts noto-fonts-emoji noto-fonts-cjk ttf-dejavu inter-font ttf-jetbrains-mono-nerd
# 9.8 Chrome system titlebar
pkill -TERM -f '^/opt/google/chrome/chrome --' 2>/dev/null || true
sleep 2
python3 - <<'PY'
import json, os, glob, shutil, tempfile
base = os.path.expanduser("~/.config/google-chrome")
paths = [os.path.join(base,"Default","Preferences")] + sorted(glob.glob(os.path.join(base,"Profile *","Preferences")))
for p in paths:
    if not os.path.exists(p): continue
    try:
        d = json.load(open(p))
    except Exception:
        continue
    d.setdefault("browser",{})["custom_chrome_frame"] = False
    if not os.path.exists(p+".bak"): shutil.copy2(p, p+".bak")
    fd,t = tempfile.mkstemp(dir=os.path.dirname(p))
    with os.fdopen(fd,"w") as f: json.dump(d,f,separators=(",",":"))
    os.chmod(t,0o600); os.replace(t,p)
PY
# 9.9 OpenCode CLI
curl -fsSL https://opencode.ai/v2/install | bash
# 10. Wi-Fi power-save OFF + automatic DNS (Cloudflare + Google, IPv4 & IPv6)
sudo mkdir -p /etc/NetworkManager/conf.d/
echo -e "[connection]
wifi.powersave = 2" | sudo tee /etc/NetworkManager/conf.d/disable-wifi-powersave.conf
# Apply DNS only to real Wi-Fi / Ethernet connections (handles names with spaces)
nmcli -t -f NAME,TYPE connection show | grep -E ':(802-11-wireless|802-3-ethernet)$' | cut -d: -f1 | while IFS= read -r conn; do
sudo nmcli connection modify "$conn" \
ipv4.dns "1.1.1.1 8.8.8.8" ipv4.ignore-auto-dns yes \
ipv6.dns "2606:4700:4700::1111 2001:4860:4860::8888" ipv6.ignore-auto-dns yes
done
sudo systemctl restart NetworkManager
# 11. Cleanup + SSD trim timer
sudo pacman -Sc --noconfirm
sudo systemctl enable --now fstrim.timer
# 12. Create 16GB swap file (idempotent + filesystem-aware: ext4 / btrfs)
if [ ! -f /swapfile ]; then
ROOT_FS=$(findmnt -no FSTYPE /)
if [ "$ROOT_FS" = "btrfs" ]; then
sudo btrfs filesystem mkswapfile --size 16g /swapfile
else
sudo fallocate -l 16G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
fi
fi
sudo swapon /swapfile 2>/dev/null || true
grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
# 13. Mask unwanted KDE user services (baloo file indexer + discover notifier)
mkdir -p ~/.config/systemd/user
ln -sf /dev/null ~/.config/systemd/user/kde-baloo.service
ln -sf /dev/null ~/.config/systemd/user/kde-baloo-idle-monitor.service
ln -sf /dev/null ~/.config/systemd/user/app-org.kde.discover.notifier@autostart.service
echo "==========================================="
echo " Setup complete. Rebooting in 5 seconds..."
echo "==========================================="
sleep 5
sudo reboot
