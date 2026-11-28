# Simon OS — Own Installer Spec

**Status:** v1.0, 2026-11-28. The installer is Calamares, fully
branded Simon OS. The user's instruction: "Install per click kiya
to base walo ka kuch ni hona chahiye, apna hona chahiye usme jaise
time set karna, date, ya kuch select karna. Sab apna daal diyo."

## 1. Why Calamares (and why not the alternatives)

| Option | Verdict | Reason |
|---|---|---|
| Calamares, Simon-branded | **YES — v1** | The standard own-brand installer. Every string, colour, logo, screen order and module is configurable. Used by real distros. Themeable to 100% Simon OS. |
| Ubiquity (Ubuntu installer) | NO | The old LinkVy recipe used it unchanged. It says "Ubuntu" in places that cannot be overridden, and its screens are Ubuntu's design. The user explicitly rejected base branding in the install flow. |
| Writing an installer from scratch | NO | Partitioning + bootloader + user creation + error handling is a multi-month project with real data-loss risk if wrong. Calamares already does all of it, tested by thousands of installs. The "own" part is the design and the flow, not the disk code. |
| No installer (copy files by script) | NO | No partition choice, no timezone/keyboard/user setup, no bootloader install, no error recovery. Unacceptable for a real install. |

## 2. Branding rules (apply to every installer screen, no exceptions)

- Product name: **Simon OS**. Version: **1.0**. No other OS name
  anywhere: no "Ubuntu", "Xubuntu", "Ubiquity", "XFCE", "GNOME",
  "Debian", "Linux" as a product name. ("Linux" may appear inside a
  technical string only if Calamares itself puts it there, e.g. a
  partition type — never as a title or heading.)
- Background: white `#f8f9fa`, windows white `#ffffff`, text
  `#0f172a`, secondary text `#475569`, accent `#2563eb`,
  amber accent `#d97706` for warnings.
- Logo: S monogram, black tile, white S — top-left of every screen,
  48px, with "SimonOS" in Hanken Grotesk 600 next to it.
- Font: Hanken Grotesk for all text, JetBrains Mono for disk sizes,
  times and code-like values.
- Buttons: primary button blue `#2563eb`, white text, radius 12px,
  label in sentence case ("Install Simon OS", "Back", "Next").
  Destructive action ("Erase all disks") is a red button only on
  the Disk screen, after the warning text.
- Language: English only in v1 (the OS default is English).
- Window: 1024×640 minimum, centred, traffic-light buttons
  (red/yellow/green) matching the desktop.

## 3. Screens in order (exactly these, no extra screens)

### Screen 1 — Welcome

- Title: "Welcome to Simon OS"
- Subtitle: "Simon OS 1.0 — clean, fast, yours."
- S logo large (96px) centred above the title.
- Language selector: English (only option in v1, shown but
  disabled with the note "More languages in v2").
- One checkbox: "Install Simon OS" is the only path; there is no
  "Try Simon OS" button here — the live desktop already is the
  try-out. The installer is only opened from the live desktop.
- Buttons: [Quit] [Next →]

### Screen 2 — Location / Time

- Title: "Where are you?"
- Map of the world (Calamares `locale` module map), click to pick.
  Default: **Asia/Kolkata** (IST), pre-selected. The map click sets
  the timezone; the timezone name shows under the map.
- Date and time fields: date picker (default: today's date),
  time field (default: current time, IST). Both editable — the
  user's "time set karna, date" requirement.
- A line under the fields: "Simon OS will use Indian Standard Time
  (IST, UTC+5:30) unless you change it here."
- Buttons: [← Back] [Next →]

### Screen 3 — Keyboard

- Title: "Keyboard"
- Layout list: English (US) default, English (India) second,
  others searchable. Layout preview: a small on-screen keyboard
  that highlights keys as you type in the test box.
- Test box: "Type here to test your keyboard."
- Variant: default. No "B/N broken keys" handling here — that is a
  hardware fact about the user's laptop, not an installer option.
- Buttons: [← Back] [Next →]

### Screen 4 — User

- Title: "Who will use Simon OS?"
- Fields, in order:
  - Your name (text, e.g. "Simon User" placeholder — the real name
    the user types replaces it; never pre-filled with a real name)
  - Username (auto-suggested from the name, lowercase, editable;
    must be lowercase letters/numbers, no spaces)
  - Password (password field, strength meter: weak / fair / strong)
  - Confirm password (must match; mismatch blocks Next with
    "Passwords do not match.")
  - Computer name (auto: `simon-os`, editable)
- Checkboxes:
  - [x] "Require my password to log in" — **checked by default,
    cannot be unchecked in v1.** Auto-login is OFF, so the white
    lock screen always shows after boot (user's instruction).
  - [ ] "Log in automatically" — **not shown in v1.** Deliberately
    removed, not just unchecked.
- Avatar picker: S initial (default) or a photo from the live
  system. Optional.
- Buttons: [← Back] [Next →]

### Screen 5 — Disk

- Title: "Where should Simon OS live?"
- Warning box at the top, amber: "This will erase everything on
  the selected disks. There is no backup and no undo. Make sure
  your files are already saved somewhere else."
- Disk list (detected at runtime, real names and sizes):
  - 128 GB SSD — "Install Simon OS here" (selected by default)
  - 931 GB HDD — "Erase and use as storage" (selected by default)
- One option, selected by default, and the only option in v1:
  **"Erase all disks — full wipe"**. It wipes the SSD (install
  target) and the HDD (second disk) and creates:
  - SSD: EFI system partition 512 MB (FAT32), root `/` ext4 (rest
    of the SSD), swap file 2 GB (no separate swap partition —
    3.7 GB RAM laptop, swap file is enough and simpler).
  - HDD: single ext4 partition, mounted as `/data`, labelled
    "Simon Data".
- What is NOT offered in v1: "Install alongside another OS",
  "Manual partitioning", "Encrypt the disk". Those are v2. If the
  user picks the disk screen and the HDD is missing (e.g. removed),
  the installer shows "Second disk not found — only the SSD will
  be erased" and continues; it never fails the install for a
  missing second disk.
- A final confirmation line, typed by the user: the user must tick
  "I understand everything on these disks will be erased" before
  Next is enabled. No tick, no Next.
- Buttons: [← Back] [Install Simon OS →] (the Next button on this
  screen is the install button; its label changes to make that clear)

### Screen 6 — Install (progress)

- Title: "Installing Simon OS"
- Progress bar (blue fill on light track) + percentage.
- Step list, each step checked off as it finishes, with Simon OS
  wording (never Calamares/Ubuntu wording):
  1. "Preparing your disks"
  2. "Copying Simon OS files"
  3. "Setting up your user"
  4. "Setting the time and keyboard"
  5. "Installing the Simon OS boot screen"
  6. "Installing the white lock screen"
  7. "Finishing up"
- Below the steps, a rotating tip (changes every 8 seconds):
  "Tip: Press Super and type to search anything.",
  "Tip: Your files live in Files, on the dock.",
  "Tip: Check for updates in Settings."
- No "Cancel" button once copying has started (Calamares default
  behaviour — cancelling mid-copy corrupts the install).
- A "Show details" expander with the real log, collapsed by default.

### Screen 7 — Done

- Title: "Simon OS is ready"
- S logo, "Welcome to Simon OS 1.0" and the user's name.
- Summary: what was installed (Simon OS 1.0 on the 128 GB SSD,
  931 GB HDD as Simon Data, timezone Asia/Kolkata, username).
- One primary button: [Restart now] — restarts into the clean boot
  → white lock screen → desktop.
- Secondary link: "Remove the pen drive before the laptop restarts,
  or it will boot from the pen drive again."

## 4. Calamares modules (in order)

From `installer/calamares/settings.conf`. Modules run in this order:

1. `welcome` — Screen 1.
2. `locale` — Screen 2 (map, timezone Asia/Kolkata default, date/time).
3. `keyboard` — Screen 3.
4. `users` — Screen 4. Auto-login is not offered: `users.conf` sets
   `displayAutologin: false` (checkbox hidden) and
   `doAutologin: false` (never applied).
5. `partition` — Screen 5 (erase-all-disks, SSD + HDD plan).
6. `shellprocess` (`simon-wipe-second-disk`) — wipes the HDD
   before partitioning. Runs once, before `partition` writes its
   layout. Config in `installer/calamares/shellprocess.conf`.
7. `mount` — mounts the new system (Calamares internal).
8. `unpackfs` — copies the live system (Calamares internal).
9. `machineid`, `fstab`, `locale` (system), `keyboard` (system),
   `localecfg`, `users` (system), `displaymanager`,
   `grubcfg`, `initramfs`, `umount` — Calamares internal steps,
   in Calamares' standard order. Their on-screen names are
   overridden to the Screen 6 wording above via `branding.conf`.
10. `finished` — Screen 7.

## 5. Calamares files in this repo

| File | What it is |
|---|---|
| `installer/calamares/settings.conf` | Module order, instance IDs, `dontChroot` flags. |
| `installer/calamares/branding.conf` | All strings, colours, logo, window size, slideshow off. |
| `installer/calamares/users.conf` | Users module: `displayAutologin: false`, `doAutologin: false` — the auto-login checkbox is not shown and autologin is never applied. |
| `installer/calamares/shellprocess.conf` | The wipe-second-disk job (runs `simon-wipe-second-disk.sh`). |
| `installer/calamares/simon-wipe-second-disk.sh` | Real script: finds every non-removable disk except the install target and the live USB, zaps it with `sgdisk --zap-all`, writes a fresh GPT. Refuses to run if it cannot identify the live USB. |

## 6. What the installer must never show

- The word "Ubuntu" / "Xubuntu" / "Ubiquity" anywhere.
- A "Try Ubuntu" / "Install Ubuntu" button.
- The old LinkVy name or the old orange bolt.
- Fictional hardware (M3 Pro, 32 GB, 1 TB, APFS, T2).
- A second OS in the disk list (the live USB is not a disk choice;
  it is hidden from the Disk screen).

## 7. Test checklist (live USB)

- [ ] "Install Simon OS" opens Calamares, first screen is Simon OS
      Welcome — no Ubuntu/Xubuntu/Ubiquity text
- [ ] Location defaults to Asia/Kolkata, date/time editable
- [ ] Keyboard layout selectable, test box works
- [ ] User screen: password mismatch blocks Next; auto-login option
      is absent (not just unchecked)
- [ ] Disk screen: both disks listed with real sizes, erase-all is
      the only option, tick-box gates Next
- [ ] Install progress shows the 7 Simon OS steps, tips rotate
- [ ] Done screen shows the real summary and Restart works
- [ ] After restart: clean boot → white lock screen → desktop,
      user from the installer can log in
