# Simon OS v1.0

**Simon OS is a custom PC operating system for one laptop, built on a
Linux base, with everything you see made Simon's own.**

- **Name:** Simon OS, version **1.0** (build 1.0)
- **Base:** Xubuntu 24.04.5 minimal ISO (Ubuntu 24.04 + Xfce) — the engine
  underneath. No kernel is written from scratch: the Linux kernel is
  ~43 million lines, a usable desktop from zero is 2–5 lakh lines of our
  own code and 2–3 years of work. The base is the right call; the look,
  the boot, the installer, the lock screen and the apps are ours.
- **Target laptop:** HP Laptop 15q-by0xx, AMD A9-9420 dual-core,
  3.7 GB RAM, 128 GB SSD (install target) + 931 GB HDD,
  Realtek RTL8723DE WiFi. Fedora 44 is on it now and is wiped at install.
- **Design:** Alabaster Light — macOS-style frosted glass, white
  `#f8f9fa` background, dark text `#0f172a`, blue accent `#2563eb`,
  amber accent `#d97706`, S monogram logo (black square, white S),
  Hanken Grotesk UI font + JetBrains Mono. This **replaces** the old
  Aurora Flow dark blue-purple look and the old orange bolt logo.
  The old bolt is gone. The S is the logo.
- **Boot promise:** one clean boot. No GRUB menu, no three animations,
  no pause after opening. Power on → black screen with S logo +
  "SimonOS" + progress bar → white lock screen → desktop.
- **Installer:** fully our own. Calamares, themed Simon OS from the
  first click to Restart. No Ubuntu / Xubuntu / Ubiquity text anywhere
  in the install flow. See `installer/simon-installer-spec.md`.

## What is in this repo (local, not pushed yet)

| Path | What it is |
|---|---|
| `README.md` | This file. |
| `build-recipe-simon-v1.md` | Full build recipe, step by step, with the screen-to-component mapping. |
| `lock-screen-white.md` | White lock screen spec (the user never sent a lock screen file, so this one is designed here, white, per instruction). |
| `installer/simon-installer-spec.md` | Own-installer design: every screen, every field, Calamares modules, branding rules. |
| `installer/calamares/` | Real Calamares config: `settings.conf`, `branding.conf`, `shellprocess.conf` (wipe second disk), `simon-wipe-second-disk.sh`. |
| `build/simonos-customize.sh` | Runs inside the chroot. Rebrands, themes, installs apps, clean boot, Plymouth, GRUB, lock screen, updater. |
| `build/simon-update-check.sh` | Updater: checks GitHub Releases for a newer Simon OS. |
| `build/simonos-build.sh` | ISO remaster driver. Output: `simon-os-v1.0-amd64.iso`. |
| `theme/SIMON-DESIGN-TOKENS.md` | Palette, fonts, logo, light/dark rules. |
| `theme/wallpaper.svg` | Alabaster Light wallpaper (replaces the old aurora wallpaper). |
| `theme/simon-logo.svg` | S monogram logo (from the boot screen). |
| `theme/simon-boot.svg` | Plymouth boot background (dark, S logo + SimonOS). |
| `theme/plymouth/simonos/` | Plymouth theme (`simonos.plymouth`). |
| `theme/plank/Simon/` | Plank dock theme (frosted light dock). |
| `design/` | The 4 HTML design screens the user sent, copied unchanged as reference. |

## Design reference (the 4 screens the user sent, 2026-11-28)

1. `design/simonos_boot_loader.html` — dark boot: S logo in a glass
   square, "SimonOS", Build 24.1.09, progress bar 72%, "Mounting APFS
   root filesystem...", top bar "SIMON T2 SECURE ENCLAVE", bottom
   Esc / Recovery / Diagnostics / Toggle Log.
2. `design/simonos_desktop_clean_edition.html` — light Alabaster
   desktop: frosted top bar (SimonOS + File/Edit/View/Go/Window/Help,
   centre search pill, WiFi/Bluetooth/Battery 98%, clock), left icons
   (SimonOS SSD, Applications, Documents, Projects, Photos & Media,
   Cloud Drive, Trash), bottom frosted dock (Files, Browser, Mail,
   Notes, Terminal, Photos, Music, App Store, Settings).
3. `design/simonos_desktop_files_window.html` — same desktop + Files
   window open on Documents (Favorites / Locations / Tags sidebar).
4. `design/simonos_desktop_settings_window.html` — same desktop +
   Settings window open on Appearance (Alabaster Light / Obsidian Dark
   / Automatic Sun, Accent Color, Transparency toggle, hardware card).

## Honest limits (encoded in the recipe, not hidden)

- **Plymouth cannot run HTML/JS.** The boot HTML is a design
  reference only. The real boot is a static dark image (S logo +
  "SimonOS") with Plymouth's own progress bar. No animated shimmer,
  no live console drawer, no "Toggle Log" at boot.
- **The screens show fictional hardware** — Simon Silicon M3 Pro,
  32 GB, 1 TB, APFS, T2 Secure Enclave. The real laptop is AMD A9,
  3.7 GB RAM, 128 GB SSD. About / System Info must show the **real**
  specs read from the machine, never the fictional ones.
- **Real Xfce cannot copy macOS 1:1.** Target is 90% of the look:
  frosted top bar, frosted dock, left desktop icons, white windows
  with traffic-light buttons, Hanken Grotesk. Xfce panels do real blur
  only through the compositor; the recipe uses solid white at high
  opacity where blur is not available.
- **No lock screen file was sent.** The white lock screen in
  `lock-screen-white.md` is designed here from the desktop screens.
  If the user sends a lock screen file later, it replaces that spec.

## Install flow (short version)

1. Cloud build (GitHub Actions, see recipe §8) → `simon-os-v1.0-amd64.iso`.
2. Write the ISO to the pen drive, boot the laptop from it, live-test
   (checklist in the recipe §9). **Do not install until the live
   desktop actually looks like Simon OS** — this is the lesson from
   the old LinkVy run #6, where the live desktop stayed stock Xubuntu
   because theming was written only to `/etc/skel`.
3. Click **Install Simon OS** on the live desktop → own installer:
   Welcome → Location/Time → Keyboard → User → Disk (erase SSD + HDD,
   full wipe, no backup) → Install → Done → Restart.
4. First boot: clean boot → white lock screen → Alabaster desktop.

## Updater (v1 → v2 model)

- Version file: `/etc/simon-os-release` — `SIMON_OS_VERSION=1.0`.
- Settings → Check Updates runs `/usr/local/bin/simon-update-check`,
  which reads the latest GitHub Release tag. v1 has no v2 release yet,
  so it shows "You're up to date — Simon OS v1.0 is the latest version"
  plus the real last-checked time.
- Ubuntu security/package updates still come from Ubuntu's repos
  (`apt`). They do not change the Simon OS version number. The Simon OS
  version only changes when a Simon OS release is installed.

## GitHub — IMPORTANT, read before pushing

- **Do NOT create or edit `.github/workflows/*` in this repo.**
  The GitHub App cannot edit workflow files; only the repo owner can.
  The owner must create `.github/workflows/build.yml` by hand (the
  recipe §8 gives the exact workflow, step by step) and dispatch the
  build from the Actions tab. Pushing the files in this folder is safe;
  pushing a workflow file from here will fail.
- Repo name (proposed): `Simon-OS`, public (same reason as before:
  public = unlimited free Actions minutes). The old repo
  `rohit9edit-dev/LinkVy-Os` stays as the LinkVy OS archive; Simon OS
  is a new repo, not a rename of the old one, so the old run #9 ISO
  is not lost.
- The updater points at the new repo
  (`rohit9edit-dev/Simon-OS`). Until the repo exists and has a Release
  `v1.0`, the updater reports "could not check for updates" and the
  system is still fully usable.

## Status

- 2026-11-28: files written locally in `~/workspace/simon-os/`.
  **Not pushed to GitHub yet.**
- Next step: owner creates the `Simon-OS` repo, pushes these files,
  creates `.github/workflows/build.yml` by hand from the recipe §8,
  dispatches the build, downloads the ISO, live-tests it.
