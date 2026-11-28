#!/usr/bin/env bash
# Simon OS v1.0 — ISO remaster driver.
# Runs on the GitHub Actions runner (as root via sudo).
# Base: Xubuntu 24.04.5 minimal ISO -> customized Simon OS ISO.
# Method: unpack the ISO, unsquashfs the live filesystem (the minimal
# ISO has TWO casper layers: minimal.squashfs + minimal.live.squashfs
# — casper mounts every *.squashfs as an overlay, live layer on top),
# customize the merged tree in a chroot, repack it into the top layer,
# rebuild a bootable ISO reusing the original El Torito boot parameters.
set -euo pipefail

VERSION="${VERSION:-1.0}"
BASE_ISO_URL="${BASE_ISO_URL:-https://cdimage.ubuntu.com/xubuntu/releases/24.04/release/xubuntu-24.04.5-minimal-amd64.iso}"
BASE_ISO_NAME="$(basename "$BASE_ISO_URL")"
WORK="${GITHUB_WORKSPACE:-$PWD}/work"
OUT="${GITHUB_WORKSPACE:-$PWD}/output"
REPO="${GITHUB_WORKSPACE:-$PWD}"

mkdir -p "$WORK" "$OUT"
cd "$WORK"
echo "workspace: $WORK"

echo "== [0/9] Ensure build tools (self-install with retries) =="
# The workflow installs these too, but if that step ever hiccups the
# build should not die here — install any missing tool, up to 3 tries.
missing=0
for t in unsquashfs mksquashfs xorriso rsvg-convert curl wget rsync; do
  command -v "$t" >/dev/null 2>&1 || missing=1
done
[ -f /usr/lib/ISOLINUX/isolinux.bin ] || missing=1
if [ "$missing" = 1 ]; then
  for i in 1 2 3; do
    echo "installing build tools (attempt $i/3)..."
    apt-get update -y && apt-get install -y squashfs-tools xorriso isolinux librsvg2-bin wget curl rsync && break || sleep 15
  done
fi
for t in unsquashfs mksquashfs xorriso rsvg-convert curl wget rsync; do
  command -v "$t" >/dev/null 2>&1 || { echo "ERROR: required tool missing after retries: $t"; exit 1; }
done

echo "== [1/9] Download base ISO =="
curl -fL --retry 3 -o "$BASE_ISO_NAME" "$BASE_ISO_URL"
ls -lh "$BASE_ISO_NAME"

echo "== [2/9] Verify SHA256 =="
curl -fL -o SHA256SUMS.txt https://cdimage.ubuntu.com/xubuntu/releases/24.04/release/SHA256SUMS
grep "$BASE_ISO_NAME" SHA256SUMS.txt | sha256sum -c -

echo "== [3/9] Extract ISO contents =="
mkdir -p iso
xorriso -osirrox on -indev "$BASE_ISO_NAME" -extract / iso
ls -lh iso/casper/

echo "== [4/9] Unpack the live filesystem =="
# The Xubuntu 24.04.5 MINIMAL ISO has no filesystem.squashfs. Its live
# system is two casper layers (Ubuntu 24.04 casper mounts EVERY
# *.squashfs in casper/ as an overlay, minimal.live.squashfs on top):
#   minimal.squashfs      (654M)  base layer
#   minimal.live.squashfs (1.3G)  live desktop layer (top, wins on overlap)
# unsquashfs cannot merge into an existing dir (fatal "File exists"),
# so unpack each layer separately, then merge with the live layer on top.
# unsquashfs exits non-zero when it cannot create device nodes
# (environments without CAP_MKNOD). The missing static nodes are
# harmless: [5/9] bind-mounts /dev over them, and the live system mounts
# devtmpfs at boot. So tolerate the failure only when the tree clearly
# extracted (spot-check the rootfs markers).
unpack_layer () {
  local dest="$1" src="$2"
  if ! unsquashfs -d "$dest" "$src"; then
    echo "unsquashfs exited non-zero for $src - checking the tree..."
    [ -d "$dest/usr" ] && [ -f "$dest/etc/os-release" ] || { echo "ERROR: $src did not unpack"; exit 1; }
    echo "tree looks complete; continuing (device nodes may be missing)"
  fi
}
mkdir -p rootfs-minimal rootfs-live rootfs
unpack_layer rootfs-minimal iso/casper/minimal.squashfs
unpack_layer rootfs-live iso/casper/minimal.live.squashfs
rsync -a rootfs-minimal/ rootfs/
rsync -a rootfs-live/ rootfs/
rm -rf rootfs-minimal rootfs-live
df -h .

echo "== [5/9] Customize inside chroot =="
cp /etc/resolv.conf rootfs/etc/resolv.conf
mount --bind /dev rootfs/dev
mount -t proc proc rootfs/proc
mount -t sysfs sys rootfs/sys
cp "$REPO/build/simonos-customize.sh" rootfs/simonos-customize.sh
cp "$REPO/build/simon-update-check.sh" rootfs/usr/local/bin/simon-update-check
chmod +x rootfs/usr/local/bin/simon-update-check
cp "$REPO/build/simon-live-fix.sh" rootfs/usr/local/bin/simon-live-fix.sh
chmod +x rootfs/usr/local/bin/simon-live-fix.sh

# Theme assets: convert the repo's SVGs to PNGs on the runner, copy
# into the image at their final paths.
mkdir -p rootfs/usr/share/backgrounds \
  rootfs/usr/share/plymouth/themes/simonos \
  rootfs/usr/share/icons/simon \
  rootfs/usr/share/pixmaps \
  rootfs/usr/share/calamares/branding/simon
rsvg-convert -w 1920 -h 1080 "$REPO/theme/wallpaper.svg" -o rootfs/usr/share/backgrounds/simon-alabaster.png
rsvg-convert -w 1920 -h 1080 "$REPO/theme/simon-boot.svg" -o rootfs/usr/share/plymouth/themes/simonos/simon-boot.png
for size in 16 48 96 192 512; do
  rsvg-convert -w "$size" -h "$size" "$REPO/theme/simon-logo.svg" \
    -o "rootfs/usr/share/icons/simon/simon-logo-${size}.png"
done
cp rootfs/usr/share/icons/simon/simon-logo-96.png rootfs/usr/share/pixmaps/simon-logo.png
cp rootfs/usr/share/icons/simon/simon-logo-192.png rootfs/usr/share/calamares/branding/simon/simon-logo.png
cp rootfs/usr/share/backgrounds/simon-alabaster.png rootfs/usr/share/calamares/branding/simon/simon-alabaster.png
cp rootfs/usr/share/backgrounds/simon-alabaster.png rootfs/usr/share/calamares/branding/simon/simon-welcome.png

# Plymouth theme (the .plymouth file; the boot PNG is already above).
cp "$REPO/theme/plymouth/simonos/simonos.plymouth" rootfs/usr/share/plymouth/themes/simonos/simonos.plymouth

# Plank dock theme.
mkdir -p rootfs/usr/share/plank/themes/Simon
cp "$REPO/theme/plank/Simon/dock.theme" rootfs/usr/share/plank/themes/Simon/dock.theme

# Calamares: branding + module configs + wipe script.
cp "$REPO/installer/calamares/branding.conf" rootfs/usr/share/calamares/branding/simon/branding.conf
mkdir -p rootfs/etc/calamares
cp "$REPO/installer/calamares/settings.conf" rootfs/etc/calamares/settings.conf
mkdir -p rootfs/usr/share/calamares/modules
cp "$REPO/installer/calamares/shellprocess.conf" rootfs/usr/share/calamares/modules/shellprocess.conf
cp "$REPO/installer/calamares/users.conf" rootfs/usr/share/calamares/modules/users.conf
cp "$REPO/installer/calamares/displaymanager.conf" rootfs/usr/share/calamares/modules/displaymanager.conf
cp "$REPO/installer/calamares/simon-wipe-second-disk.sh" rootfs/usr/local/bin/simon-wipe-second-disk.sh
chmod +x rootfs/usr/local/bin/simon-wipe-second-disk.sh

chroot rootfs /bin/bash /simonos-customize.sh
rm -f rootfs/simonos-customize.sh
umount rootfs/sys rootfs/proc rootfs/dev || true

echo "== [6/9] Rebuild live initrd so the LIVE boot shows the Simon splash =="
# Plymouth lives in the initrd, not just in the rootfs. The chroot's
# update-initramfs (run by simonos-customize.sh) regenerated the
# installed kernel's initrd; copy it over the live casper initrd so
# the live session boots with the Simon splash too. If this step
# fails, warn and continue: the installed system still gets the
# Simon splash (Calamares runs update-initramfs at install), only
# the live boot falls back to the default splash.
if ls rootfs/boot/initrd.img-* >/dev/null 2>&1; then
  NEW_INITRD="$(ls -t rootfs/boot/initrd.img-* | head -1)"
  echo "copying $NEW_INITRD -> iso/casper/initrd"
  cp "$NEW_INITRD" iso/casper/initrd || echo "WARNING: could not replace live initrd" >&2
else
  echo "WARNING: no initrd.img found in rootfs, live boot keeps default splash" >&2
fi

echo "== [7/9] Repack the filesystem =="
# Repack the merged tree into the TOP layer (minimal.live.squashfs) so
# casper's overlay serves our customized system; the base layer
# (minimal.squashfs) stays untouched underneath it.
rm -f iso/casper/minimal.live.squashfs
mksquashfs rootfs iso/casper/minimal.live.squashfs -comp xz -b 1M -noappend
du -sx --block-size=1 rootfs | cut -f1 > iso/casper/filesystem.size
chroot rootfs dpkg-query -W --showformat='${Package}\t${Version}\n' > iso/casper/filesystem.manifest || true

echo "== [8/9] Rebuild the ISO =="
# Reuse the original ISO's El Torito boot parameters, only changing
# the volume id and the output file.
xorriso -indev "$BASE_ISO_NAME" -report_el_torito as_mkisofs > mkisofs_args.txt
cat mkisofs_args.txt
NEW_VOLID="Simon OS v${VERSION}"
NEW_OUT="$OUT/simon-os-v${VERSION}-amd64.iso"
python3 - "$NEW_VOLID" "$NEW_OUT" iso <<'PYEOF'
import shlex, subprocess, sys
volid, out, isodir = sys.argv[1], sys.argv[2], sys.argv[3]
raw = open("mkisofs_args.txt").read().strip()
args = shlex.split(raw)
# xorriso's report prints only the mkisofs options, one per line, with
# NO "xorriso -as mkisofs" prefix (newer xorriso omits it). The rebuild
# command must start with it, so strip any prefix that is there and add it.
while args and args[0] in ("xorriso", "-as", "mkisofs"):
    args.pop(0)
args = ["xorriso", "-as", "mkisofs"] + args
# Replace -V and -o.
saw_v = False
saw_o = False
i = 0
while i < len(args):
    if args[i] == "-V" and i + 1 < len(args):
        args[i + 1] = volid
        saw_v = True
        i += 2
        continue
    if args[i] == "-o" and i + 1 < len(args):
        args[i + 1] = out
        saw_o = True
        i += 2
        continue
    i += 1
# The last arg is the ISO source dir; make sure it is our extracted dir.
if args[-1] != isodir:
    args.append(isodir)
# Insert -o / -V if the report did not carry them.
if not saw_o:
    args.insert(-1, "-o")
    args.insert(-1, out)
if not saw_v:
    args.insert(-1, "-V")
    args.insert(-1, volid)
print("Running:", " ".join(shlex.quote(a) for a in args))
subprocess.run(args, check=True)
PYEOF

echo "== [9/9] Checksums + permissions =="
ls -lh "$OUT/"
sha256sum "$OUT/simon-os-v${VERSION}-amd64.iso" > "$OUT/SHA256SUMS"
cat "$OUT/SHA256SUMS"
# The upload-artifact step runs as the runner user, not root.
if [ -n "${SUDO_USER:-}" ]; then
  chown -R "$SUDO_USER:$SUDO_USER" "$OUT" || true
fi
echo "DONE."
