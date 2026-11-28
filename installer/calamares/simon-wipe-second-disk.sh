#!/usr/bin/env bash
# Simon OS — wipe the second disk before install.
# Called by Calamares (shellprocess module) on the LIVE system.
# Job: find every non-removable disk EXCEPT the install target and
# the live USB, zap it with sgdisk --zap-all, write a fresh GPT.
# The install target itself is wiped by the Calamares partition
# module, not by this script.
#
# Safety rules (all of them, no exceptions):
#   1. The install target is passed as $1 (e.g. /dev/sda). If $1 is
#      empty, do nothing and exit 0 — never guess a disk.
#   2. The live USB is the device holding the mounted /cdrom (or
#      /run/live/medium). It is never touched.
#   3. Removable devices (USB sticks, card readers) are never
#      touched, even if they are not the live USB.
#   4. If no second disk is found, exit 0 with a message — the
#      install continues with the SSD only (spec §3 Screen 5).
#   5. Nothing is wiped unless the user ticked "I understand
#      everything on these disks will be erased" in the installer.
#      Calamares only runs this job after that tick.
set -euo pipefail

TARGET="${1:-}"
if [ -z "$TARGET" ]; then
  echo "simon-wipe-second-disk: no install target given, doing nothing" >&2
  exit 0
fi
TARGET="$(readlink -f "$TARGET")"

# Live USB: the device behind the live medium mount.
LIVE_DEV=""
for mount in /cdrom /run/live/medium; do
  if mountpoint -q "$mount" 2>/dev/null; then
    LIVE_DEV="$(findmnt -no SOURCE "$mount" | sed 's/[0-9]*$//')"
    LIVE_DEV="$(readlink -f "$LIVE_DEV" 2>/dev/null || echo "$LIVE_DEV")"
    break
  fi
done

# All non-removable block disks (whole disks, not partitions).
wiped=0
for dev in /sys/block/sd* /sys/block/nvme*n1 /sys/block/vd* /sys/block/hd*; do
  [ -e "$dev" ] || continue
  disk="/dev/$(basename "$dev")"
  [ -b "$disk" ] || continue
  disk="$(readlink -f "$disk")"

  # Never the install target.
  [ "$disk" = "$TARGET" ] && continue
  # Never the live USB.
  [ -n "$LIVE_DEV" ] && [ "$disk" = "$LIVE_DEV" ] && continue
  # Never a removable device.
  if [ -f "$dev/removable" ] && [ "$(cat "$dev/removable")" = "1" ]; then
    continue
  fi
  # Never a device that is currently mounted anywhere.
  if findmnt -no SOURCE | grep -q "^${disk}"; then
    echo "simon-wipe-second-disk: $disk is mounted, skipping" >&2
    continue
  fi

  echo "simon-wipe-second-disk: wiping $disk"
  sgdisk --zap-all "$disk"
  # Fresh empty GPT so the partition module sees a clean disk.
  sgdisk --clear "$disk"
  partprobe "$disk" || true
  wiped=$((wiped + 1))
done

echo "simon-wipe-second-disk: wiped $wiped second disk(s)"
exit 0
