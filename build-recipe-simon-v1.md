# Simon OS v1.0 — Build Recipe

**Date:** 2026-11-28
**Status:** v1.0.1 live-test fixes pushed to `rohit9edit-dev/Simon-OS`
main (see §11). The first ISO (built from commit 30a8c90) was live-tested
on the laptop on 2026-11-28 and found 5 bugs; all 5 are fixed here.
No new ISO has been built from the fixes yet — trigger a build, then
live-test again before installing.
**Target laptop:** HP Laptop 15q-by0xx, AMD A9-9420 dual-core,
3.7 GB RAM, 128 GB SSD (install target) + 931 GB HDD,
Realtek RTL8723DE WiFi. Fedora 44 currently on it, wiped at install.
**Name:** Simon OS v1.0. The old name LinkVy OS is retired for the OS.
The old orange bolt logo is retired. The S monogram is the logo.
**Design:** Alabaster Light (see `theme/SIMON-DESIGN-TOKENS.md`).
This replaces the old Aurora Flow dark blue-purple design.

## 0. What changed since LinkVy OS v1 (and what did not)

Kept from LinkVy OS, because it worked:

- Base Xubuntu 24.04.5 minimal, cloud build on GitHub Actions,
  remaster by hand (no Cubic — Cubic is GUI-driven, not scriptable),
  two casper squashfs layers, repack into the top layer.
- The run #6 lesson: every desktop config is written to **both**
  `/etc/skel` (new users) **and** `/home/xubuntu` (the live user).
  Writing only to `/etc/skel` left the live desktop stock Xubuntu.
- Brave as the only browser, IST timezone, hostname rule, updater
  checking GitHub Releases, version file in `/etc/`.
- Only the 128 GB SSD is wiped on install; the 931 GB HDD is left
  completely untouched (user decision 2026-11-28 21:30 IST — this
  supersedes the 2026-11-11 full-wipe-of-both-drives call).

Changed for Simon OS:

- Name, hostname, version file, updater, repo: `LinkVy OS` →
  `Simon OS`, `linkvy-os` → `simon-os`, `/etc/linkvy-os-release` →
  `/etc/simon-os-release`, repo `LinkVy-Os` → new repo `Simon-OS`.
- Design: Aurora Flow dark → Alabaster Light. Default theme is
  **Light**, not Arc-Dark. No aurora wallpaper; the wallpaper is the
  Alabaster mesh in `theme/wallpaper.svg`.
- No big centre Conky clock. The user's clean desktop screen has no
  centre clock — the clock lives in the top bar only. Conky is not
  installed.
- Boot is clean-boot first: GRUB hidden, quiet boot, one Plymouth
  animation. This is the user's main pain (his laptop showed GRUB
  → 1st animation → 2nd animation → 3rd animation → pause).
- Installer is no longer Ubiquity. It is Calamares, fully themed
  Simon OS. See `installer/simon-installer-spec.md`.
- Lock screen is white Alabaster. See `lock-screen-white.md`.
- The fullscreen Home app and the real Settings Center are v2.
  v1 ships the themed Xfce desktop + Thunar + xfce4-settings, with
  the Simon Settings Appearance spec in the Settings screen.

## 1. Base

- **Start from Xubuntu 24.04.5 minimal ISO**
  (`xubuntu-24.04.5-minimal-amd64.iso`, 3.0 GB:
  https://cdimage.ubuntu.com/xubuntu/releases/24.04/release/xubuntu-24.04.5-minimal-amd64.iso).
  Ubuntu 24.04 + Xfce, minimal variant — smaller download, smaller
  rootfs, faster build; we add only what we need. The workflow
  downloads it at build time. The base ISO is NOT stored in this repo.
- Build method: GitHub Actions workflow on `ubuntu-latest` (free
  cloud build; the local VM has only ~7.5 GB disk, a full ISO build
  cannot run there).
- Repo: `Simon-OS` on GitHub, **PUBLIC** (public = unlimited free
  Actions minutes; private = 2,000/month. Personal details must NOT
  go in the repo).
- Result of each build: a bootable live ISO, published as a GitHub
  Release asset, `simon-os-v1.0-amd64.iso`.

## 2. Screen-to-component mapping

Every screen the user sent maps to exactly one real component.
Nothing in the HTML runs in the OS — the HTML is the design
reference, the component is the real thing.

| # | User screen (in `design/`) | Real component in v1 | How it is built |
|---|---|---|---|
| 1 | `simonos_boot_loader.html` — dark boot, S logo in glass square, "SimonOS", Build 24.1.09, progress bar, "Mounting APFS..." | **Plymouth theme `simonos`** (two-step module) | Static dark image `theme/simon-boot.svg` → PNG at build time, S logo + "SimonOS" + build line. Plymouth draws its own progress bar. GRUB hidden, `quiet splash`, no boot text. See §5. |
| 2 | `simonos_desktop_clean_edition.html` — light Alabaster desktop, frosted top bar, centre search pill, WiFi/Bluetooth/Battery 98%, clock, left icons, bottom frosted dock | **Xfce desktop** | Top panel (32px, white 0.92) with S menu, search launcher (xfce4-appfinder), systray, PulseAudio, power, IST clock. Left desktop icons via `~/Desktop/*.desktop`. Bottom dock = Plank with the `Simon` theme. Wallpaper = `theme/wallpaper.svg` → PNG. GTK = Greybird light + Simon `gtk.css` overrides. See §4. |
| 3 | `simonos_desktop_files_window.html` — Files window on Documents, Favorites / Locations / Tags sidebar | **Thunar, themed** | Thunar with Greybird light, Simon icon set (Papirus), sidebar shortcuts: Documents, Downloads, Applications, Recents, SimonOS SSD (`/`), Cloud Drive (`~/Cloud Drive`), External Backup. Window buttons red/yellow/green via the xfwm4 Greybird theme. File grid shows folders + files exactly as in the screen; the sample file names in the screen (Client Presentations, Brand Assets 2025, SimonOS_Architecture.pdf) are prototype sample data and are NOT created on the real system. |
| 4 | `simonos_desktop_settings_window.html` — Settings, Appearance open, Alabaster Light / Obsidian Dark / Automatic Sun, Accent Color, Transparency toggle, hardware card | **xfce4-settings + Simon Settings spec** | v1: xfce4-settings-manager themed light, plus a Simon "Appearance" page that sets Light/Dark/Auto (Light default, Dark = Arc-Dark fallback labelled Obsidian Dark), accent colour, transparency toggle (compositor on/off), icon size. The hardware card in v1 shows **real** specs read from the machine — see §4.5. The full Simon Settings Center app is v2. |

What is deliberately dropped from the screens (with the reason):

- **"Mounting APFS root filesystem..."** — APFS is Apple's
  filesystem. Simon OS uses ext4. The boot status line is removed;
  Plymouth shows no status text at all (clean boot).
- **"SIMON T2 SECURE ENCLAVE", "100W PD CONNECTED", "SECURE
  CRYPTO-ENGINE ACTIVE", "ID: SMN-9021-X"** — fictional Apple-style
  hardware. Removed. The real boot shows only S logo + SimonOS +
  progress bar.
- **Esc / Recovery / Diagnostics / Toggle Log footer** — there is
  no HTML console at boot. Recovery lives in GRUB (hold Shift at
  power-on to show the hidden menu, "Simon OS (recovery mode)").
  Diagnostics is a Settings → About → Diagnostics button in v2.
- **"Simon Silicon M3 Pro / 32 GB LPDDR5X / 1 TB NVMe / 642 GB
  available"** — fictional. About shows real values (see §4.5).
- **"Version 1.2.4 (Build 24E52)"** in the Settings screen —
  prototype version. Real version is **1.0 (Build 1.0)** from
  `/etc/simon-os-release`.
- **AirDrop** in the Files sidebar — Apple-only. Removed; the
  Favorites list is Recents, Applications, Documents, Downloads.
- **Safari / Mail / Notes app names** — the dock shows the real
  apps: Files, Brave (browser), Terminal, Photos, Music, App Store,
  Settings. Mail and Notes are not preinstalled in v1 (installable
  from the App Store).

## 3. What gets removed (default Ubuntu/Xubuntu look)

- Firefox and any other browsers (Brave is the only browser;
  Firefox stays installable from the App Store if ever needed).
- Thunderbird — not essential.
- Ubuntu orange Yaru theme, default wallpaper, default GNOME/Xfce
  branding — the whole default look is stripped. No "Xubuntu" text
  anywhere the user can see.
- Conky — not installed. No centre clock (design has none).
- Ubiquity installer — removed, replaced by Calamares (see §6).

## 4. What gets added (preinstalled — light, only the useful apps)

| App | Real package | Notes |
|---|---|---|
| Brave (default browser) | `brave-browser` (Brave's official apt repo) | Default browser, everywhere |
| Files | Thunar (Xfce default) | File manager, themed per §2 row 3 |
| Terminal | `xfce4-terminal` | **Essential** — real terminal, JetBrains Mono 12 |
| Settings | `xfce4-settings` + Simon Appearance page | Main settings ours; deep settings stay Ubuntu's |
| App Store | GNOME Software + Flatpak support | Play-Store-like store |
| Music | Rhythmbox | Music player |
| Photos | Ristretto | Image viewer |
| Text Editor | Mousepad | Notes / light editing |
| Calculator | `gnome-calculator` | |
| Dock | Plank + `Simon` theme | Bottom centre dock, zoom 150% |
| Installer | Calamares + Simon branding | Own installer, see §6 |
| Lock | light-locker + LightDM GTK greeter (white) | White lock screen, see `lock-screen-white.md` |

Everything else (VS Code, VLC, GIMP, LibreOffice, OBS Studio,
Inkscape, Telegram, Mail, Notes) is **installable from the App
Store**, not preinstalled — keeps the ISO light and the laptop fast.

### 4.1 Theming — Alabaster Light

- Wallpaper: `theme/wallpaper.svg` → 1920×1080 PNG at build time,
  `/usr/share/backgrounds/simon-alabaster.png`. Light mesh, no aurora.
- GTK theme: Greybird (light, Xfce native) + Simon overrides in
  `~/.config/gtk-3.0/gtk.css` (background `#f8f9fa`, surface
  `#ffffff`, text `#0f172a`, accent `#2563eb`). Written to both
  `/etc/skel` and `/home/xubuntu`.
- Icon theme: Papirus (light, clean, installed from repos).
  The S logo is installed as the system logo at 16/48/96/192/512 px.
- Window manager: xfwm4, Greybird theme, compositor ON, shadows on,
  150 ms fade. Window buttons are the traffic-light circles
  (red `#FF5F56`, yellow `#FFBD2E`, green `#27C93F`) via the
  Greybird xfwm4 theme as shipped; the exact macOS button glyphs
  are not reproduced — the colours are.
- Fonts: Hanken Grotesk (UI, downloaded from Google Fonts at build
  time — it is not in the Ubuntu repos; if the download fails the
  build continues with system sans and warns loudly, it does not
  fail) + JetBrains Mono (`fonts-jetbrains-mono` package).
- Top panel: 32px, white at 0.92 opacity, S menu (Whisker menu,
  title "SimonOS"), centre search launcher (xfce4-appfinder),
  systray, PulseAudio, power manager, IST clock (JetBrains Mono).
  Panel config is written to both `/etc/skel` and `/home/xubuntu`.
- Left desktop icons: `~/Desktop/*.desktop` files — SimonOS SSD,
  Applications, Documents, Projects, Photos & Media, Cloud Drive,
  Trash. Written to both `/etc/skel/Desktop` and
  `/home/xubuntu/Desktop`.
- Dock: Plank, bottom centre, icon size 48, zoom 150%, theme
  `Simon` (`theme/plank/Simon/dock.theme`). Launchers: Brave,
  Files, Terminal, App Store, Settings, Menu (xfce4-appfinder).
  Photos and Music are in the dock only as launchers for Ristretto
  and Rhythmbox — same icons as the screens, real apps behind them.
- Name everywhere: **Simon OS**. Version in About: **1.0**.

### 4.2 About credit

Small "Based on Ubuntu 24.04 LTS" line in exactly one place:
Settings → About SimonOS. Nowhere else. (Trademark rule: a
modified Ubuntu cannot be called Ubuntu; Linux Mint / Pop!_OS do
exactly this.)

### 4.3 Lock screen (white)

Full spec in `lock-screen-white.md`. Short version: LightDM GTK
greeter, white Alabaster, S logo, big IST clock + date, user avatar
+ name, password field, bottom WiFi / battery / time. No dark
theme on the lock screen. Auto-login is OFF — the lock screen
always shows after boot, per the user's "boot se lock screen tak"
instruction.

### 4.4 Updater (v1 → v2 model)

- **Version file:** `/etc/simon-os-release` —
  `SIMON_OS_NAME=Simon OS`, `SIMON_OS_VERSION=1.0`.
- **Settings → Check Updates** runs `/usr/local/bin/simon-update-check`:
  - It checks the `Simon-OS` GitHub Releases for a newer version tag.
  - v1 has no v2 release yet → "You're up to date — Simon OS 1.0
    is the latest version" + real Last checked time.
  - When v2 is published: the updater downloads the v2 update
    payload from the release and applies it, bumps the version file
    to 2.0. User files stay untouched.
- **Separate from Ubuntu updates:** Ubuntu security/package updates
  still come from Ubuntu's normal repos (`apt`) — they do not change
  the Simon OS version number.

### 4.5 About / System Info — REAL specs only

The Settings hardware card must be filled at runtime from the
machine, never from the design HTML. Values on the target laptop:

| Field | Real value (target laptop) | Source at runtime |
|---|---|---|
| CPU | AMD A9-9420 Radeon R5, 2 cores | `/proc/cpuinfo` |
| Memory | 3.7 GB | `free -m` |
| Storage | 128 GB SSD + 931 GB HDD | `lsblk` |
| Display | HP 15q, 1366×768 (verify on live test) | `xrandr` |
| WiFi | Realtek RTL8723DE | `lspci` |
| OS | Simon OS 1.0 (Build 1.0), Based on Ubuntu 24.04 LTS | `/etc/simon-os-release` |

If a value cannot be read, the field shows "Not detected" — it
never shows a fictional value.

## 5. Clean boot spec (the fix for the user's main pain)

The user's laptop showed: GRUB "select Linux" → 1st animation →
2nd animation → 3rd animation → pause after opening. Simon OS
boot is exactly one thing:

```
Power on
  → HP BIOS logo (1–2 s, cannot be removed — it is the BIOS)
  → black screen, S logo + "SimonOS" + Plymouth progress bar
  → white lock screen
  → Alabaster desktop
```

How it is built:

- `/etc/default/grub`: `GRUB_TIMEOUT_STYLE=hidden`,
  `GRUB_TIMEOUT=0`, `GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"`,
  `GRUB_DISTRIBUTOR="Simon OS"`,
  `GRUB_BACKGROUND=/usr/share/backgrounds/simon-alabaster.png`.
  Hold Shift at power-on to show the menu (recovery entry).
  After install, Calamares runs `update-grub` on the installed
  system, so this file is what the installed GRUB uses.
- Plymouth theme `simonos` (two-step module) installed to
  `/usr/share/plymouth/themes/simonos/`, set as default,
  `update-initramfs -u` run in the chroot. The build script also
  copies the regenerated initrd into `iso/casper/initrd` so the
  **live** boot shows the Simon splash too; if that step fails the
  build continues with a warning and the installed system still
  gets the Simon splash (live boot falls back to the default
  splash — recorded in the build log, not hidden).
- No boot text, no second or third animation. The old Fedora
  Plymouth + GNOME animations are gone because the base is
  Xubuntu minimal, not Fedora.
- Services trimmed for fast boot: `systemd-analyze` target is
  under 25 s from GRUB to lock screen on the target laptop
  (measured on the live USB test; if it is slower, the recipe
  lists the slow services in the test log and they are disabled
  in the next build — no silent slowness).
- The two OSes that caused the GRUB menu (Fedora on SSD, old
  Ubuntu on HDD): only the SSD is wiped at install, so Fedora is
  gone; the old Ubuntu stays on the HDD but is never booted —
  GRUB is hidden (timeout 0) and boots the SSD directly, so
  there is only one boot entry ever.

## 6. Installer (own installer — Calamares)

Full design in `installer/simon-installer-spec.md`. Short version:

- **Why Calamares:** writing an installer from scratch is a
  multi-month project (partitioning, encryption, bootloader,
  user creation, error handling). Calamares is the standard
  own-brand installer used by real distros; it is fully themeable
  — every string, colour, logo and screen order is ours. Ubiquity
  cannot be fully rebranded (it says Ubuntu in places that cannot
  be overridden), which is why Ubiquity is out.
- **Why not Ubiquity:** the old LinkVy recipe used Ubiquity
  unchanged, and the user explicitly said: "Install per click kiya
  to base walo ka kuch ni hona chahiye, apna hona chahiye."
  Calamares with Simon branding satisfies that; Ubiquity does not.
- Screens in order: Welcome → Location/Time → Keyboard → User →
  Disk → Install → Done. Every screen is white Alabaster, S logo,
  Hanken Grotesk, "Simon OS" strings only.
- Disk screen: **Erase the 128 GB SSD only, full wipe of the SSD**
  is the default and the only option offered in v1. The installer
  wipes only the SSD (install target, via the partition module).
  The 931 GB HDD is never touched (user decision 2026-11-28).
- The installer is launched from the live desktop by an
  "Install Simon OS" desktop icon and dock entry. It does not
  auto-start (the user live-tests first).

## 7. GitHub Actions workflow (the cloud build)

The workflow file **cannot** be created by the assistant — the
GitHub App cannot edit `.github/workflows/*`. The repo owner must
create `.github/workflows/build.yml` by hand in the GitHub web UI
(or by pushing from his own machine). The workflow below is the
exact content to paste. It runs on `ubuntu-latest`:

```yaml
name: Build Simon OS ISO
on:
  workflow_dispatch:
    inputs:
      version:
        description: "Simon OS version"
        required: true
        default: "1.0"
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install build tools
        run: |
          sudo apt-get update -y
          sudo apt-get install -y squashfs-tools xorriso isolinux \
            librsvg2-bin wget curl rsync
      - name: Build ISO
        env:
          VERSION: ${{ inputs.version }}
        run: sudo bash build/simonos-build.sh
      - name: Upload ISO artifact
        uses: actions/upload-artifact@v4
        with:
          name: simon-os-v${{ inputs.version }}-iso
          path: output/
```

Then, inside the chroot, `build/simonos-build.sh` runs (steps in
the script itself, §8 below):

1. Download Xubuntu 24.04.5 minimal ISO, verify SHA256.
2. Extract ISO, unpack both casper squashfs layers, merge
   (live layer on top).
3. Copy in `build/simonos-customize.sh`,
   `build/simon-update-check.sh`, theme SVGs, Plymouth theme,
   Plank theme, Calamares branding/config, installer files.
4. Convert SVGs to PNG (wallpaper 1920×1080, boot 1920×1080,
   logo at 16/48/96/192/512 px) with `rsvg-convert`.
5. Run `chroot rootfs /bin/bash /simonos-customize.sh`.
6. Rebuild the live initrd in the chroot (`update-initramfs -u`)
   and copy it to `iso/casper/initrd` so the live boot shows the
   Simon splash (warn and continue if this fails).
7. Repack the merged tree into `minimal.live.squashfs`, rebuild
   the ISO reusing the original El Torito parameters, volume id
   `Simon OS v1.0`, output `output/simon-os-v1.0-amd64.iso`.
8. SHA256, upload as artifact + publish as GitHub Release `v1.0`.
9. Download ISO → write to the pen drive → live USB test.

## 8. Live USB test checklist (before installing)

- [ ] Boots from the pen drive (UEFI), **no GRUB menu shows**
- [ ] Boot shows only: black screen, S logo, "SimonOS", progress
      bar — no text, no second animation
- [ ] White lock screen shows (S logo, big IST clock + date,
      password field), unlock works
- [ ] Desktop is Alabaster Light: white top bar with S menu +
      search pill + WiFi/Bluetooth/Battery + IST clock, left icons,
      bottom frosted dock — **NOT stock Xubuntu**
- [ ] Wallpaper is the Alabaster mesh (not aurora, not Xubuntu default)
- [ ] Files opens, sidebar shows Documents/Downloads/Applications/
      Recents/SimonOS SSD/Cloud Drive, window buttons red/yellow/green
- [ ] Settings opens, Appearance shows Alabaster Light selected,
      About shows **real** specs (AMD A9-9420, 3.7 GB, 128 GB SSD)
- [ ] Brave opens, default browser; App Store opens, an app installs
- [ ] Terminal opens, JetBrains Mono
- [ ] WiFi connects (RTL8723DE — test this first, driver can be flaky)
- [ ] Settings → Check Updates shows "Simon OS 1.0 is the latest
      version" (or "could not check" until the repo has a Release —
      that is expected before the first Release exists)
- [ ] Speed feels smooth on 3.7 GB RAM, no lag on the desktop
- [ ] "Install Simon OS" opens the Calamares installer, first screen
      is Simon OS Welcome — **no Ubuntu/Xubuntu/Ubiquity text**

Do NOT install until every box above is checked. If the live
desktop is stock Xubuntu again, stop: the theming did not reach
the live user, and the fix is in `simonos-customize.sh` (the
`/etc/skel` + `/home/xubuntu` step), not in the laptop.

## 9. Steps after this recipe

1. Owner creates repo `Simon-OS` (public), pushes these files.
2. Owner creates `.github/workflows/build.yml` by hand from §7
   (assistant cannot do this step).
3. Dispatch the build → ISO → download.
4. Live USB test (checklist §8).
5. Install from the live desktop (Calamares, erase SSD + HDD).
6. First boot: clean boot → white lock screen → desktop.
7. Post-install check (same checklist, on the installed system).
8. v2 (updater): real Settings Center app, Home app, wallpaper
   collection, icon pack, shutdown/restart screens, Obsidian Dark
   as a full theme.

## 10. Open items (do not block the v1 build)

- The user never sent a lock screen file. The white lock screen
  spec in `lock-screen-white.md` is the design; if he sends a lock
  screen file later, it replaces the spec.
- His verdict on the live USB test of the Simon v1 ISO.
- Which apps matter first in v2 (real Settings Center is already
  first).
- Personal AI agent bundling — after the agent itself runs on his
  laptop, not in v1.

## 11. v1.0.1 live-test fixes (2026-11-28, after first ISO)

First ISO (commit 30a8c90) live-tested on the laptop 2026-11-28. Five
bugs found, all in the build, all fixed in this repo (no build run yet
from the fixes). Root causes were verified against Calamares upstream
source and Ubuntu 24.04 package lists, not guessed.

1. **Calamares would not start** ("invalid settings"). `settings.conf`
   used camelCase `dontChroot` / `quitAtEnd` (Calamares wants hyphenated
   `dont-chroot` / `quit-at-end`), had no `branding:` key, and was missing
   `prompt-install`, `oem-setup`, `hide-back-and-next-during-exec`.
   Fixed: all 6 required keys present, `branding: simon`. The
   shellprocess instance id was `shellprocess@wipe-second-disk` — the
   `@` makes `InstanceKey::validate()` reject it; fixed to the bare id
   `wipe-second-disk` (Calamares forms `shellprocess@wipe-second-disk`
   from module + id itself). `modules-search: [ local ]` was KEPT:
   "local" expands to the system module directory, and ModuleManager
   searches ONLY the listed paths — deleting the line would leave
   Calamares with no modules at all. Redundant instance entries for
   partition / keyboard / summary / welcome were dropped (no .conf
   files exist for them in the base package; modules use defaults).
   New `installer/calamares/displaymanager.conf` (`displaymanagers:
   [ lightdm ]`) — the displaymanager module FAILS the install if the
   list is empty, and no config ships with the base package.
2. **Installer launcher untrusted / timed out.** Exec is now
   `sh -c "sudo -E calamares"` (passwordless sudo in the live session;
   pkexec would need a password the live user does not have), plus
   `TryExec` and `StartupNotify`. New live-fix script
   (`build/simon-live-fix.sh`, `--user` mode) also sets the gio
   `metadata::xfce-exe-checksum` on every desktop launcher — Xfce
   needs that as well as the executable bit to trust a launcher.
3. **Lock emblems on desktop icons.** The build chowned files to UID
   999; casper creates the live user with UID 1000 (since casper
   1.486). Fallback changed to 1000, and the live-fix script
   (`--root` mode) re-chowns the live user's home by name at session
   start as a safety net.
4. **Stock Xubuntu wallpaper, not Alabaster.** Since xfdesktop 4.11
   the backdrop property is `monitor<NAME>` (e.g. `monitoreDP-1`),
   not `monitor0`. The live-fix script sets the Simon wallpaper via
   `xfconf-query` on the monitor properties xfdesktop actually uses
   (discovered at session start); the static XML keeps `monitor0` as
   a fallback and now also sets `image-show`.
5. **Stock "Install Xubuntu" icon.** Its source .desktop files are
   removed from the image, and the live-fix script deletes any copy
   casper re-creates on the desktop at boot.

**Not yet proven:** whether Calamares now starts — that can only be
proven by booting the new ISO. Trigger a build, live-test, then install.

**Second-disk wipe — RESOLVED by the user's call 2026-11-28
21:30 IST:** wipe ONLY the 128 GB SSD, ignore the rest. The
wipe-second-disk shellprocess instance was removed from
settings.conf entirely (the script was broken anyway — it took
the target as `$1` but was called with no argument, so it wiped
nothing). The HDD is never touched by the installer in v1.
