#!/usr/bin/env bash
# Simon OS — live-session first-boot fixups.
# Runs ONCE per live boot from Xfce autostart (the two autostart entries
# are created by build/simonos-customize.sh in the live user's home and
# in /etc/skel). Two modes:
#   --root : run as root via passwordless sudo. Fixes ownership and
#            permissions of the live user's files (the image was built
#            as root, so files the build created land in the live
#            session owned by the wrong UID and Xfce shows a lock
#            emblem on them), marks the desktop launchers executable,
#            and removes the stock Ubuntu installer icons from the
#            desktop.
#   --user : run as the live user. Marks every ~/Desktop launcher
#            trusted — Xfce needs the gio metadata::xfce-exe-checksum
#            (SHA-256 of the file) as well as the executable bit, or it
#            shows "Untrusted application launcher" — and applies the
#            Simon wallpaper to every monitor/workspace xfdesktop
#            actually uses (since xfdesktop 4.11 the backdrop property
#            is /backdrop/screen0/monitor<NAME>/workspaceN/last-image,
#            e.g. monitoreDP-1, NOT monitor0, so the static xfconf XML
#            in the image alone is not enough).
# Live-session only: exits immediately on an installed system
# (/proc/cmdline has no boot=casper there). Idempotent; a marker file
# stops repeat runs within a boot.
set -u
WALLPAPER="/usr/share/backgrounds/simon-alabaster.png"

is_live() {
  grep -q 'boot=casper' /proc/cmdline 2>/dev/null
}

mode="${1:-}"
is_live || exit 0

case "$mode" in
  --root)
    MARKER="/tmp/simon-live-fix-root.done"
    [ -f "$MARKER" ] && exit 0

    # The live user is whoever sudo is running as — by name, so the
    # right UID is used no matter what the build assumed (casper
    # creates the live user with UID 1000; the v1.0 build chowned to
    # 999 and every file showed a lock).
    LIVE_USER="${SUDO_USER:-$(logname 2>/dev/null || echo xubuntu)}"
    LIVE_HOME="$(getent passwd "$LIVE_USER" | cut -d: -f6)"
    [ -n "$LIVE_HOME" ] || LIVE_HOME="/home/$LIVE_USER"
    [ -d "$LIVE_HOME" ] || exit 0

    # Everything the build created under the live user's home belongs
    # to them now. Do not touch anything else.
    for d in "$LIVE_HOME/Desktop" "$LIVE_HOME/Documents" "$LIVE_HOME/Projects" \
             "$LIVE_HOME/Pictures" "$LIVE_HOME/Cloud Drive" "$LIVE_HOME/.config"; do
      [ -e "$d" ] || continue
      chown -R "$LIVE_USER:$LIVE_USER" "$d" 2>/dev/null || true
    done
    # Desktop launchers must be executable to be trusted.
    for f in "$LIVE_HOME"/Desktop/*.desktop; do
      [ -f "$f" ] || continue
      chmod 755 "$f" 2>/dev/null || true
      chown "$LIVE_USER:$LIVE_USER" "$f" 2>/dev/null || true
    done
    # Stock Ubuntu installer icons: casper re-creates these on the
    # desktop at boot from the snap's .desktop file, so deleting them
    # in the image is not enough — remove any copy that landed here.
    rm -f "$LIVE_HOME/Desktop/ubuntu-desktop-bootstrap_ubuntu-desktop-bootstrap.desktop" \
          "$LIVE_HOME/Desktop/ubiquity.desktop" 2>/dev/null || true

    touch "$MARKER"
    ;;
  --user)
    MARKER="$HOME/.config/simon-live-fix.done"
    [ -f "$MARKER" ] && exit 0
    mkdir -p "$HOME/.config"

    # Wait for xfconfd to be reachable (autostart can run before it).
    for _ in $(seq 1 15); do
      xfconf-query -c xfce4-desktop -l >/dev/null 2>&1 && break
      sleep 1
    done

    # Trust every desktop launcher: Xfce checks the stored checksum
    # against the file's current content.
    for f in "$HOME"/Desktop/*.desktop; do
      [ -f "$f" ] || continue
      sum="$(sha256sum "$f" 2>/dev/null | awk '{print $1}')"
      [ -n "$sum" ] || continue
      gio set -t string "$f" metadata::xfce-exe-checksum "$sum" 2>/dev/null || true
    done

    # Apply the Simon wallpaper on every backdrop property xfdesktop
    # actually uses (discovered, not guessed).
    if [ -f "$WALLPAPER" ]; then
      found=0
      while read -r prop; do
        [ -n "$prop" ] || continue
        found=1
        xfconf-query -c xfce4-desktop -p "$prop" -s "$WALLPAPER" 2>/dev/null || true
        ws="${prop%/last-image}"
        xfconf-query -c xfce4-desktop -p "$ws/image-style" -n -t int -s 5 2>/dev/null || true
        xfconf-query -c xfce4-desktop -p "$ws/image-show" -n -t bool -s true 2>/dev/null || true
      done <<EOF
$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '^/backdrop/screen[0-9]+/monitor[^/]+/workspace[0-9]+/last-image$')
EOF
      # Fallback if xfdesktop has not created any backdrop property
      # yet: seed the legacy monitor0 path as well.
      if [ "$found" = 0 ]; then
        for ws in 0 1 2 3; do
          xfconf-query -c xfce4-desktop -p "/backdrop/screen0/monitor0/workspace$ws/last-image" -n -t string -s "$WALLPAPER" 2>/dev/null || true
          xfconf-query -c xfce4-desktop -p "/backdrop/screen0/monitor0/workspace$ws/image-show" -n -t bool -s true 2>/dev/null || true
        done
      fi
      xfdesktop --reload 2>/dev/null || true
    fi

    touch "$MARKER"
    ;;
  *)
    echo "usage: $0 --root|--user" >&2
    exit 2
    ;;
esac

exit 0
