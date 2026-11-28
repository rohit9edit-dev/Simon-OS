# Simon OS — White Lock Screen

**Status:** designed here 2026-11-28. The user sent 4 screens but no
lock screen file, and instructed "lock screen white me bana diyo".
If he sends a lock screen file later, that file replaces this spec.

## 1. When it shows

- After every boot, after the Plymouth splash. Auto-login is OFF.
- After suspend / lid close / screen lock (Super+L, or idle 5 min).
- After "Lock" from the S menu.
- The lock screen is the **same** screen as the login screen
  (LightDM GTK greeter). There is one white screen, not two
  different ones.

## 2. Layout (top to bottom, 1366×768 and 1920×1080)

```
┌──────────────────────────────────────────────────────┐
│  (white Alabaster background, mesh wallpaper,        │
│   40% white overlay so text stays readable)          │
│                                                      │
│              ┌────────────┐                          │
│              │  S logo    │   64px black tile        │
│              │  (white S) │                          │
│              └────────────┘                          │
│                                                      │
│              10:24                                   │
│              Friday, 28 November 2026                │
│              (IST, JetBrains Mono for time,          │
│               Hanken Grotesk for date)               │
│                                                      │
│         ┌──────────────────────┐                     │
│         │  (avatar circle)     │                     │
│         │  Simon User          │                     │
│         │  SimonID Admin       │                     │
│         └──────────────────────┘                     │
│                                                      │
│         ┌──────────────────────────────┐             │
│         │  Password  ••••••••  [→]    │             │
│         └──────────────────────────────┘             │
│              Wrong password? Try again.              │
│              (only after a failed attempt)           │
│                                                      │
│  WiFi: Connected     Battery: 98%      10:24 IST     │
└──────────────────────────────────────────────────────┘
```

Exact values:

| Element | Value |
|---|---|
| Background | Alabaster mesh wallpaper (`/usr/share/backgrounds/simon-alabaster.png`) + white overlay at 40% opacity |
| S logo | 64px black tile (`#0f172a`, radius 16px), white S, centred, top third of screen |
| Clock | 72px JetBrains Mono 600, `#0f172a`, format `HH:MM` (24-hour, IST) |
| Date | 16px Hanken Grotesk 500, `#475569`, format `Friday, 28 November 2026` |
| Avatar | 64px circle, grey `#e1e3e4` fill with S initial if no photo is set; the user's photo if one is set in Settings (never the stock photo from the design HTML — that portrait is a placeholder) |
| Name | 16px Hanken Grotesk 600, `#0f172a` — the username from the installer (default "Simon User" only until the installer name is entered) |
| Subtitle | 11px JetBrains Mono 500, uppercase, `#94a3b8` — "SimonID Admin" only if that is the account type; otherwise the account's real role |
| Password field | 280px wide, 40px tall, white `#ffffff`, 1px border `rgba(0,0,0,0.10)`, radius 12px, 14px Hanken Grotesk, placeholder "Password", Enter or → button submits |
| Show password | Eye icon inside the field, right side (LightDM greeter supports this) |
| Failed attempt | Field border turns red `#ba1a1a`, message "Wrong password? Try again." in 12px `#ba1a1a` under the field. No lockout counter on screen. After 5 failed attempts in a row, a 30-second delay is shown ("Too many attempts. Try again in 30 seconds.") — standard LightDM behaviour, not custom code. |
| Bottom bar | 12px Hanken Grotesk 500, `#475569`, left: WiFi status, centre: nothing, right: battery % + time (IST). Same items as the desktop top bar, smaller. |
| Power controls | Bottom-right corner, outside the bottom bar: Restart and Shut Down icons (small, grey). No user switching button in v1 (single-user system). |

## 3. What it is NOT

- Not dark. The boot screen is dark; the lock screen is white.
  That contrast is intentional (dark boot → white lock → white
  desktop) and matches the screens the user sent.
- Not the design HTML. The HTML is a prototype; the real lock
  screen is the LightDM GTK greeter configured white. It cannot
  have the HTML's hover animations or the live console drawer.
- No "Simon Silicon", no "T2", no fake specs anywhere on it.
- No Ubuntu / Xubuntu text. The greeter's "session" chooser shows
  one entry only: "Simon OS".

## 4. How it is built (real components)

- **Greeter:** LightDM + `lightdm-gtk-greeter`, configured in
  `/etc/lightdm/lightdm-gtk-greeter.conf` by `simonos-customize.sh`:
  theme Greybird (light), icon theme Papirus, background
  `/usr/share/backgrounds/simon-alabaster.png`, font Hanken Grotesk,
  `hide-user-image=false`, `indicators=~host;~spacer;~clock;~power`.
- **Lock:** `light-locker` (locks on suspend/idle, calls the same
  LightDM greeter). Installed and enabled in the customize script.
  `xfce4-screensaver` is NOT used (it would show a second, different
  lock screen — exactly the "two lock screens" bug to avoid).
- **Clock:** the greeter's own clock, set to IST via the system
  timezone (`/etc/localtime` → Asia/Kolkata). No Conky on the lock
  screen.
- **Avatar:** LightDM reads `~/.face` (or the AccountsService icon).
  The installer copies the avatar chosen at install time, or leaves
  the grey S initial.
- **Password:** the user's real system password, set in the
  installer. There is no default password and no passwordless login.

## 5. Test checklist (live USB + installed)

- [ ] Boot → Plymouth → white lock screen (not dark, not stock
      Xubuntu greeter)
- [ ] Clock shows the real IST time and the real date
- [ ] S logo is the S monogram, not the old bolt
- [ ] Typing the password and pressing Enter unlocks to the desktop
- [ ] Wrong password shows the red message, does not crash
- [ ] Super+L locks to the same white screen
- [ ] Suspend/resume returns to the same white screen
- [ ] No Ubuntu / Xubuntu text on the screen
