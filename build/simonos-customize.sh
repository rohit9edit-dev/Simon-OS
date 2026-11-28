#!/usr/bin/env bash
# Simon OS v1.0 — customization, runs INSIDE the chroot as root.
# Called by build/simonos-build.sh.
#
# Base: Xubuntu 24.04.5 minimal + Alabaster Light design (the user's
# 4 HTML screens in design/). Default theme is LIGHT, not dark.
# No big centre Conky clock — the user's clean desktop has no centre
# clock; the clock lives in the top bar only. No aurora wallpaper.
# Boot is clean-boot first: GRUB hidden, one Plymouth animation.
# Installer is Calamares, Simon-branded. Lock screen is white.
#
# LESSON 2026-11-12 (found live-testing the old LinkVy run-#6 ISO):
# theming written only to /etc/skel does NOT reach the live session —
# the live user "xubuntu" already has a home dir in the image, so
# skel is never applied to it (only to users created at install
# time). So every desktop config below is written to BOTH /etc/skel
# (new users) AND /home/xubuntu (the live user), then chowned to the
# live user.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

LIVE_HOME="/home/xubuntu"
SKEL="/etc/skel"

copy_launcher () {
  # $1 = source .desktop file, $2 = target file (full path)
  if [ -f "$1" ]; then
    cp "$1" "$2"
  else
    echo "customize: launcher source missing, skipped: $1" >&2
  fi
}

echo "== customize: package lists =="
apt-get update -y

echo "== customize: remove unwanted browsers/apps =="
apt-get remove -y --purge firefox firefox-locale-* thunderbird 2>/dev/null || true
apt-get autoremove -y || true

echo "== customize: install our apps =="
apt-get install -y --no-install-recommends \
  xfce4-terminal mousepad ristretto rhythmbox gnome-calculator \
  gnome-software flatpak curl wget gnupg ca-certificates \
  greybird-gtk-theme papirus-icon-theme adwaita-icon-theme \
  fonts-jetbrains-mono xfce4-whiskermenu-plugin \
  light-locker gdisk \
  || echo "WARNING: some app installs failed (see above)" >&2

echo "== customize: install dock (Plank) =="
apt-get install -y --no-install-recommends plank \
  || echo "WARNING: plank install failed (bottom dock will be missing)" >&2

echo "== customize: install Calamares (own installer) =="
# Calamares only — NOT calamares-settings-ubuntu (that package
# brings Ubuntu branding, which is exactly what we are removing).
apt-get install -y --no-install-recommends calamares \
  || echo "WARNING: calamares install failed (no installer in live ISO)" >&2

echo "== customize: install Brave (official repo) =="
curl -fsSL https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg \
  -o /usr/share/keyrings/brave-browser-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg arch=amd64] https://brave-browser-apt-release.s3.brave.com/ stable main" \
  > /etc/apt/sources.list.d/brave-browser-release.list
apt-get update -y
apt-get install -y brave-browser

echo "== customize: Brave as default browser =="
update-alternatives --set x-www-browser /usr/bin/brave-browser || true
update-alternatives --set gnome-www-browser /usr/bin/brave-browser || true

echo "== customize: Hanken Grotesk font (Google Fonts) =="
# Hanken Grotesk is NOT in the Ubuntu repos. Download the variable
# font from google/fonts. If the download fails, the build continues
# with the system sans font and warns loudly — it does not fail.
mkdir -p /usr/share/fonts/truetype/simon
if curl -fsSL --max-time 60 \
    "https://github.com/google/fonts/raw/main/ofl/hankengrotesk/HankenGrotesk%5Bwght%5D.ttf" \
    -o /usr/share/fonts/truetype/simon/HankenGrotesk-Variable.ttf; then
  echo "customize: Hanken Grotesk downloaded"
else
  echo "WARNING: Hanken Grotesk download failed — UI falls back to system sans" >&2
fi
fc-cache -f >/dev/null 2>&1 || true

echo "== customize: timezone IST + hostname =="
ln -sf /usr/share/zoneinfo/Asia/Kolkata /etc/localtime
printf 'Asia/Kolkata\n' > /etc/timezone
printf 'simon-os\n' > /etc/hostname
sed -i 's/^127\.0\.1\.1.*/127.0.1.1\tsimon-os/' /etc/hosts || true

echo "== customize: check theme assets (converted by build.sh) =="
for f in /usr/share/backgrounds/simon-alabaster.png \
         /usr/share/plymouth/themes/simonos/simon-boot.png \
         /usr/share/pixmaps/simon-logo.png; do
  [ -f "$f" ] || echo "WARNING: theme asset missing: $f" >&2
done

echo "== customize: wallpaper + theme (Light default) =="
mkdir -p "$SKEL/.config/xfce4/xfconf/xfce-perchannel-xml" "$SKEL/.config"
mkdir -p "$SKEL/.config/plank/dock1/launchers" "$SKEL/.config/autostart"
mkdir -p "$SKEL/.config/gtk-3.0" "$SKEL/.config/gtk-4.0"
mkdir -p "$SKEL/.config/xfce4/panel/launcher-3"
mkdir -p "$SKEL/Desktop" "$SKEL/Documents" "$SKEL/Projects" "$SKEL/Pictures" "$SKEL/Cloud Drive"

cat > "$SKEL/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitor0" type="empty">
        <property name="workspace0" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/simon-alabaster.png"/>
          <property name="image-show" type="bool" value="true"/>
        </property>
        <property name="workspace1" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/simon-alabaster.png"/>
          <property name="image-show" type="bool" value="true"/>
        </property>
        <property name="workspace2" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/simon-alabaster.png"/>
          <property name="image-show" type="bool" value="true"/>
        </property>
        <property name="workspace3" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/simon-alabaster.png"/>
          <property name="image-show" type="bool" value="true"/>
        </property>
      </property>
    </property>
  </property>
</channel>
EOF

cat > "$SKEL/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-xsettings.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-xsettings" version="1.0">
  <property name="Gtk" type="empty">
    <property name="ThemeName" type="string" value="Greybird"/>
    <property name="IconThemeName" type="string" value="Papirus"/>
    <property name="FontName" type="string" value="Hanken Grotesk 10"/>
    <property name="MonospaceFontName" type="string" value="JetBrains Mono 11"/>
    <property name="CursorThemeName" type="string" value="Adwaita"/>
  </property>
  <property name="Xft" type="empty">
    <property name="Antialias" type="int" value="1"/>
    <property name="Hinting" type="int" value="1"/>
    <property name="HintStyle" type="string" value="hintslight"/>
    <property name="RGBA" type="string" value="rgb"/>
  </property>
</channel>
EOF

cat > "$SKEL/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="use_compositing" type="bool" value="true"/>
  <property name="show_frame_shadow" type="bool" value="true"/>
  <property name="show_popup_shadow" type="bool" value="true"/>
  <property name="theme" type="string" value="Greybird"/>
  <property name="title_font" type="string" value="Hanken Grotesk Bold 10"/>
  <property name="button_layout" type="string" value="CHM|"/>
  <property name="button_offset" type="int" value="6"/>
</channel>
EOF

# Top bar: 32px white bar (0.92 opacity), S menu left, search in the
# middle, systray + sound + power + IST clock right. Plugin IDs:
# 1 whiskermenu (S menu), 2 separator (expand), 3 launcher
# (xfce4-appfinder search), 4 separator (expand), 5 systray,
# 6 pulseaudio, 7 power-manager, 8 clock.
cat > "$SKEL/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="configver" type="int" value="2"/>
  <property name="panels" type="array">
    <value type="int" value="1"/>
    <property name="panel-1" type="empty">
      <property name="position" type="string" value="p=6;x=0;y=0"/>
      <property name="length" type="uint" value="100"/>
      <property name="position-locked" type="bool" value="true"/>
      <property name="size" type="uint" value="32"/>
      <property name="mode" type="uint" value="0"/>
      <property name="background-style" type="uint" value="1"/>
      <property name="background-rgba" type="array">
        <value type="double" value="1.0"/>
        <value type="double" value="1.0"/>
        <value type="double" value="1.0"/>
        <value type="double" value="0.92"/>
      </property>
      <property name="plugin-ids" type="array">
        <value type="int" value="1"/>
        <value type="int" value="2"/>
        <value type="int" value="3"/>
        <value type="int" value="4"/>
        <value type="int" value="5"/>
        <value type="int" value="6"/>
        <value type="int" value="7"/>
        <value type="int" value="8"/>
      </property>
    </property>
  </property>
  <property name="plugins" type="empty">
    <property name="plugin-1" type="string" value="whiskermenu">
      <property name="button-icon" type="string" value="simon-logo"/>
      <property name="button-title" type="string" value="SimonOS"/>
      <property name="show-button-title" type="bool" value="true"/>
      <property name="show-button-icon" type="bool" value="true"/>
    </property>
    <property name="plugin-2" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-3" type="string" value="launcher">
      <property name="items" type="array">
        <value type="string" value="appfinder.desktop"/>
      </property>
    </property>
    <property name="plugin-4" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-5" type="string" value="systray">
      <property name="size-max" type="uint" value="22"/>
    </property>
    <property name="plugin-6" type="string" value="pulseaudio">
      <property name="enable-keyboard-shortcuts" type="bool" value="true"/>
    </property>
    <property name="plugin-7" type="string" value="power-manager-plugin"/>
    <property name="plugin-8" type="string" value="clock">
      <property name="mode" type="uint" value="2"/>
      <property name="digital-format" type="string" value="%a %b %d  %I:%M %p"/>
      <property name="tooltip-format" type="string" value="%A, %d %B %Y  %H:%M"/>
      <property name="show-frame" type="bool" value="false"/>
    </property>
  </property>
</channel>
EOF

cat > "$SKEL/.config/xfce4/panel/launcher-3/appfinder.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Search SimonOS
Comment=Search SimonOS or apps...
Exec=xfce4-appfinder
Icon=system-search
Terminal=false
Categories=Utility;
OnlyShowIn=XFCE;
EOF

# Simon GTK colour overrides (Greybird base + Simon palette).
cat > "$SKEL/.config/gtk-3.0/gtk.css" <<'EOF'
/* Simon OS — Alabaster Light overrides on the Greybird base. */
@define-color theme_bg_color #f8f9fa;
@define-color theme_fg_color #0f172a;
@define-color theme_base_color #ffffff;
@define-color theme_text_color #0f172a;
@define-color theme_selected_bg_color #2563eb;
@define-color theme_selected_fg_color #ffffff;
@define-color warning_color #d97706;
@define-color error_color #ba1a1a;
EOF
cp "$SKEL/.config/gtk-3.0/gtk.css" "$SKEL/.config/gtk-4.0/gtk.css"

cat > "$SKEL/.config/mimeapps.list" <<'EOF'
[Default Applications]
x-scheme-handler/http=brave-browser.desktop
x-scheme-handler/https=brave-browser.desktop
text/html=brave-browser.desktop
EOF

echo "== customize: left desktop icons =="
# One .desktop file per icon in the user's clean-desktop screen.
# The sample file names in the design HTML are NOT created here.
cat > "$SKEL/Desktop/SimonOS SSD.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=SimonOS SSD
Comment=Simon OS system drive
Exec=thunar /
Icon=drive-harddisk
Terminal=false
Categories=System;
EOF
cat > "$SKEL/Desktop/Applications.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Applications
Comment=Search and launch apps
Exec=xfce4-appfinder
Icon=applications-other
Terminal=false
Categories=Utility;
EOF
cat > "$SKEL/Desktop/Documents.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Documents
Comment=Open your documents
Exec=thunar /home/USER_PLACEHOLDER/Documents
Icon=folder-documents
Terminal=false
Categories=Utility;
EOF
cat > "$SKEL/Desktop/Projects.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Projects
Comment=Open your projects
Exec=thunar /home/USER_PLACEHOLDER/Projects
Icon=folder
Terminal=false
Categories=Utility;
EOF
cat > "$SKEL/Desktop/Photos & Media.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Photos & Media
Comment=Open your photos
Exec=thunar /home/USER_PLACEHOLDER/Pictures
Icon=folder-pictures
Terminal=false
Categories=Utility;
EOF
cat > "$SKEL/Desktop/Cloud Drive.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Cloud Drive
Comment=Open your cloud drive folder
Exec=sh -c "thunar \"$HOME/Cloud Drive\""
Icon=folder-remote
Terminal=false
Categories=Utility;
EOF
cat > "$SKEL/Desktop/Trash.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Trash
Comment=Open the trash
Exec=thunar trash:///
Icon=user-trash
Terminal=false
Categories=Utility;
EOF
# The /home/USER_PLACEHOLDER paths above are fixed up per user below
# (skel keeps the placeholder, the live user gets /home/xubuntu).
chmod +x "$SKEL"/Desktop/*.desktop

echo "== customize: frosted bottom dock (Plank, Simon theme) =="
cat > "$SKEL/.config/plank/dock1/settings" <<'EOF'
[dock1]
alignment='center'
auto-pinning=false
hide-delay=0
hide-mode='none'
icon-size=48
items-alignment='center'
lock-items=false
monitor=''
offset=0
pinned-only=false
position='bottom'
pressure-reveal=false
show-dock-item=false
theme='Simon'
tooltips-enabled=true
unhide-delay=0
zoom-enabled=true
zoom-percent=150
EOF

LAUNCHERS="$SKEL/.config/plank/dock1/launchers"
copy_launcher /usr/share/applications/thunar.desktop "$LAUNCHERS/thunar.desktop"
copy_launcher /usr/share/applications/brave-browser.desktop "$LAUNCHERS/brave-browser.desktop"
copy_launcher /usr/share/applications/xfce4-terminal.desktop "$LAUNCHERS/xfce4-terminal.desktop"
copy_launcher /usr/share/applications/ristretto.desktop "$LAUNCHERS/ristretto.desktop"
copy_launcher /usr/share/applications/rhythmbox.desktop "$LAUNCHERS/rhythmbox.desktop"
copy_launcher /usr/share/applications/org.gnome.Software.desktop "$LAUNCHERS/org.gnome.Software.desktop"
copy_launcher /usr/share/applications/xfce-settings-manager.desktop "$LAUNCHERS/xfce-settings-manager.desktop"

cat > "$LAUNCHERS/menu.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Menu
Comment=Search and launch apps
Exec=xfce4-appfinder
Icon=system-search
Terminal=false
Categories=Utility;
OnlyShowIn=XFCE;
EOF

echo "== customize: autostart dock =="
cat > "$SKEL/.config/autostart/plank.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Simon Dock
Comment=Simon OS bottom dock
Exec=plank
Icon=plank
Terminal=false
Categories=Utility;
OnlyShowIn=XFCE;
EOF

echo "== customize: apply the same configs to the live user =="
mkdir -p "$LIVE_HOME/.config" "$LIVE_HOME/Desktop" "$LIVE_HOME/Documents" \
  "$LIVE_HOME/Projects" "$LIVE_HOME/Pictures" "$LIVE_HOME/Cloud Drive"
cp -a "$SKEL/.config/." "$LIVE_HOME/.config/"
cp -a "$SKEL/Desktop/." "$LIVE_HOME/Desktop/"
cp -a "$SKEL/Documents/." "$LIVE_HOME/Documents/" 2>/dev/null || true
cp -a "$SKEL/Projects/." "$LIVE_HOME/Projects/" 2>/dev/null || true
cp -a "$SKEL/Pictures/." "$LIVE_HOME/Pictures/" 2>/dev/null || true
cp -a "$SKEL/Cloud Drive/." "$LIVE_HOME/Cloud Drive/" 2>/dev/null || true
# Fix the placeholder home paths in the LIVE copies only.
for f in Documents Projects "Photos & Media"; do
  sed -i 's|/home/USER_PLACEHOLDER|/home/xubuntu|g' "$LIVE_HOME/Desktop/$f.desktop"
done
# The live user is 'xubuntu' in Ubuntu live sessions. Its UID is set
# by casper at boot, so resolve it instead of assuming one. Casper
# creates the live user with UID/GID 1000 (since casper 1.486, Jan
# 2023 — it used 999 before). v1.0 fell back to 999, which is why every
# file the build created showed a lock emblem in the live session: the
# booted live user is 1000, not 999. The live-fix script
# (/usr/local/bin/simon-live-fix.sh) re-chowns by name at session start
# as a safety net for any mismatch here.
LIVE_UID=$(id -u xubuntu 2>/dev/null || echo 1000)
LIVE_GID=$(id -g xubuntu 2>/dev/null || echo 1000)
chown -R "$LIVE_UID:$LIVE_GID" "$LIVE_HOME/.config" "$LIVE_HOME/Desktop" \
  "$LIVE_HOME/Documents" "$LIVE_HOME/Projects" "$LIVE_HOME/Pictures" \
  "$LIVE_HOME/Cloud Drive"

echo "== customize: clean boot — GRUB hidden, quiet splash =="
cat > /etc/default/grub <<'EOF'
# Simon OS — clean boot. No menu, no text, one Plymouth animation.
GRUB_DEFAULT=0
GRUB_TIMEOUT_STYLE=hidden
GRUB_TIMEOUT=0
GRUB_DISTRIBUTOR="Simon OS"
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
GRUB_CMDLINE_LINUX=""
GRUB_BACKGROUND=/usr/share/backgrounds/simon-alabaster.png
EOF
# Hold Shift at power-on to show the menu (recovery entry).
update-grub || echo "WARNING: update-grub failed in chroot (installer runs it again)" >&2

echo "== customize: clean boot — Plymouth Simon theme =="
# Theme files were copied into the image by build.sh.
if [ -f /usr/share/plymouth/themes/simonos/simonos.plymouth ]; then
  plymouth-set-default-theme simonos || echo "WARNING: plymouth-set-default-theme failed" >&2
  update-initramfs -u || echo "WARNING: update-initramfs failed in chroot" >&2
else
  echo "WARNING: Plymouth theme missing, boot falls back to default splash" >&2
fi

echo "== customize: white lock screen (LightDM greeter + light-locker) =="
# One lock screen only: LightDM GTK greeter. light-locker calls the
# same greeter on suspend/idle. xfce4-screensaver is NOT installed.
cat > /etc/lightdm/lightdm.conf <<'EOF'
[LightDM]
run-directory=/run/lightdm

[Seat:*]
greeter-session=lightdm-gtk-greeter
user-session=xfce
# No autologin-user line on purpose. Auto-login is OFF in Simon OS:
# the white lock screen always shows after boot.
EOF
cat > /etc/lightdm/lightdm-gtk-greeter.conf <<'EOF'
[greeter]
theme-name = Greybird
icon-theme-name = Papirus
font-name = Hanken Grotesk 10
background = /usr/share/backgrounds/simon-alabaster.png
user-background = false
hide-user-image = false
indicators = ~host;~spacer;~clock;~power
clock-format = %H:%M
EOF
# Make sure no stray autologin setting survives from the base image.
sed -i '/^autologin-user=/d; /^autologin-session=/d' /etc/lightdm/lightdm.conf || true

echo "== customize: Calamares — own installer =="
# Branding + module configs were copied into the image by build.sh.
if [ -d /usr/share/calamares/branding/simon ]; then
  echo "customize: Simon Calamares branding present"
else
  echo "WARNING: Simon Calamares branding missing" >&2
fi
if [ -f /usr/local/bin/simon-wipe-second-disk.sh ]; then
  chmod +x /usr/local/bin/simon-wipe-second-disk.sh
fi
# "Install Simon OS" launcher on the desktop and in the menu.
# v1.0 FIX (live test 2026-11-28): the old launcher used plain
# "Exec=calamares". As a normal user that cannot start the installer,
# and with no trust metadata, Xfce showed "Untrusted application
# launcher" and Launch Anyway timed out.
# Upstream Calamares ships Exec=sh -c "pkexec calamares", but pkexec's
# policy (com.github.calamares.calamares.pkexec.run) requires admin
# authentication (auth_admin) and the live user has NO password, so
# pkexec fails for them. "sudo -E calamares" is proven: the user ran
# `sudo calamares` from the live terminal and it reached settings
# validation (the live user has passwordless sudo). -E keeps the
# session environment (DISPLAY / XDG_RUNTIME_DIR) so the GUI starts.
cat > /usr/share/applications/simon-installer.desktop <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Install Simon OS
Comment=Install Simon OS on this computer
Exec=sh -c "sudo -E calamares"
TryExec=calamares
Icon=simon-logo
Terminal=false
StartupNotify=true
Categories=System;
OnlyShowIn=XFCE;
EOF
cp /usr/share/applications/simon-installer.desktop "$SKEL/Desktop/Install Simon OS.desktop"
cp /usr/share/applications/simon-installer.desktop "$LIVE_HOME/Desktop/Install Simon OS.desktop"
chmod +x "$SKEL/Desktop/Install Simon OS.desktop" "$LIVE_HOME/Desktop/Install Simon OS.desktop"
chown "$LIVE_UID:$LIVE_GID" "$LIVE_HOME/Desktop/Install Simon OS.desktop"

# Live-session fixups, run once at first login (see
# build/simon-live-fix.sh). --root fixes ownership/permissions and
# removes stock installer icons; --user trusts the desktop launchers
# and applies the Simon wallpaper on the monitors xfdesktop actually
# uses. The Exec lines check boot=casper first, so on an installed
# system these entries are harmless no-ops and never invoke sudo.
# Written to BOTH /etc/skel and the live user's home: the live home
# comes from the image, but skel covers the case where the live home
# is built from skel. (This section runs after the skel->live-home
# copy above, so both locations are written explicitly.)
for AUTO_HOME in "$SKEL" "$LIVE_HOME"; do
  mkdir -p "$AUTO_HOME/.config/autostart"
  cat > "$AUTO_HOME/.config/autostart/simon-live-fix-root.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Version=1.0
Name=Simon OS live-session fix (root)
Comment=Fix live-session file ownership and remove stock installer icons
Exec=sh -c "grep -q boot=casper /proc/cmdline && sudo /usr/local/bin/simon-live-fix.sh --root"
Terminal=false
X-GNOME-Autostart-enabled=true
EOF
  cat > "$AUTO_HOME/.config/autostart/simon-live-fix-user.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Version=1.0
Name=Simon OS live-session fix
Comment=Trust desktop launchers and apply the Simon wallpaper
Exec=sh -c "grep -q boot=casper /proc/cmdline && /usr/local/bin/simon-live-fix.sh --user"
Terminal=false
X-GNOME-Autostart-enabled=true
EOF
done
chown -R "$LIVE_UID:$LIVE_GID" "$LIVE_HOME/.config/autostart"

# Remove the stock Ubuntu installer launchers so only "Install Simon
# OS" is offered. The "Install Xubuntu" desktop icon is placed by
# casper at boot from the ubuntu-desktop-bootstrap snap's .desktop
# file, so deleting the source files stops it being offered — and the
# live-fix script removes any copy casper still manages to place on
# the desktop at session start.
rm -f /usr/share/applications/ubiquity.desktop \
      /usr/share/applications/ubuntu-desktop-bootstrap.desktop \
      /var/lib/snapd/desktop/applications/ubuntu-desktop-bootstrap_ubuntu-desktop-bootstrap.desktop \
      "$SKEL/Desktop/ubiquity.desktop" \
      "$SKEL/Desktop/ubuntu-desktop-bootstrap_ubuntu-desktop-bootstrap.desktop" \
      "$LIVE_HOME/Desktop/ubiquity.desktop" \
      "$LIVE_HOME/Desktop/ubuntu-desktop-bootstrap_ubuntu-desktop-bootstrap.desktop" || true

echo "== customize: fast boot — trim unneeded services =="
# 3.7 GB RAM, dual-core: do not start what the laptop does not use.
# Bluetooth stays (tray icon). WiFi stays. These go:
systemctl disable ModemManager.service 2>/dev/null || true
systemctl disable snapd.service snapd.socket 2>/dev/null || true
systemctl disable apt-daily.timer apt-daily-upgrade.timer 2>/dev/null || true
systemctl disable cups-browsed.service 2>/dev/null || true

echo "== customize: version + updater =="
printf 'SIMON_OS_NAME=Simon OS\nSIMON_OS_VERSION=1.0\n' > /etc/simon-os-release
# simon-update-check was copied to /usr/local/bin by build.sh
chmod +x /usr/local/bin/simon-update-check || true

echo "== customize: clean up =="
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
rm -f /etc/resolv.conf
echo "customize: DONE"
