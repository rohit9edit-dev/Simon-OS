# Simon OS — Design Tokens

Source of truth for every colour, font, radius and logo rule in
Simon OS v1.0. Taken from the 4 HTML screens the user sent
2026-11-28 (`design/`). If a value is not listed here, it is not a
Simon OS value — do not invent one in the build.

## 1. Palette — Alabaster Light (default)

| Token | Hex | Use |
|---|---|---|
| `background` | `#f8f9fa` | Desktop wallpaper base, app background |
| `surface` | `#ffffff` | Windows, cards, dock, menu bar |
| `surface-subtle` | `#f1f3f5` | Sidebar, secondary panels |
| `surface-border` | `rgba(0, 0, 0, 0.06)` | Hairline borders |
| `on-surface` | `#0f172a` | Primary text |
| `on-surface-variant` | `#475569` | Secondary text |
| `on-surface-muted` | `#94a3b8` | Tertiary text, timestamps |
| `accent-blue` | `#2563eb` | Links, selection, focus rings, primary buttons |
| `accent-amber` | `#d97706` | Folder accent, highlights |

Frosted glass (from the screens, CSS values kept verbatim):

- Top menu bar: `rgba(255, 255, 255, 0.72)`, blur 24px, saturate 180%,
  1px bottom border `rgba(0, 0, 0, 0.06)`.
- Windows: `rgba(255, 255, 255, 0.88)`, blur 40px, saturate 190%,
  1px border `rgba(255, 255, 255, 0.8)`, shadow
  `0 20px 50px -12px rgba(15, 23, 42, 0.08)`.
- Dock: `rgba(255, 255, 255, 0.65)`, blur 32px, saturate 200%,
  1px border `rgba(255, 255, 255, 0.7)`, shadow
  `0 18px 45px -8px rgba(15, 23, 42, 0.12)`.

Real Xfce cannot do backdrop blur on panels. Rule for the real
system: use solid white at 0.92 opacity for the top bar and 0.85 for
the dock, with the xfwm4 compositor ON for window shadows. The
frosted *look* comes from the translucency + shadows, not from blur.

Wallpaper mesh (from `subtle-mesh-bg` in the desktop screens):

- Base `#f8f9fa`, soft radial washes `#f1f5f9`, `#eef2f6`, white,
  `#f3f4f6`, one faint amber wash `rgba(255, 251, 235, 0.25)`,
  plus a 24px dot grid at 8% black, 40% opacity.
- Implemented in `theme/wallpaper.svg`. No aurora waves, no dark
  blue-purple. The old aurora wallpaper is retired.

## 2. Palette — Boot (dark, the only dark surface in v1)

| Token | Hex | Use |
|---|---|---|
| `boot-bg` | `#1b1b1f` | Plymouth background, full screen |
| `boot-text` | `#f0f1f2` | "SimonOS" on boot |
| `boot-muted` | `#c7c6cb` | Build line, status line |
| `boot-track` | `rgba(255, 255, 255, 0.20)` | Progress track |
| `boot-fill` | `#ffffff` | Progress fill |

Boot is dark by design (it is the one dark screen, from
`simonos_boot_loader.html`). Everything after boot — lock screen,
login, desktop, windows, installer — is Alabaster Light.

## 3. Palette — Obsidian Dark (optional, Settings only)

Dark is **not** the default. It exists as a choice in
Settings → Appearance → "Obsidian Dark", and as "Automatic Sun"
(light by day, dark by night). v1 ships the Light theme fully and
the Dark theme as the same layout with dark surfaces
(`#1b1b1f` background, `#f0f1f2` text). The Dark theme is a
second GTK theme entry, not a second desktop. If Dark is not ready
at build time, the Settings option stays visible but disabled with
the text "Coming in v2" — it must never silently apply a half-dark
theme. (v1 ships Light only; the customize script installs the
Dark GTK variant as `Arc-Dark` fallback, labelled Obsidian Dark.)

## 4. Fonts

| Role | Font | Source |
|---|---|---|
| UI / body / headings | **Hanken Grotesk** 300–700 | Google Fonts (downloaded at build time, see customize script) |
| Mono / clock / labels | **JetBrains Mono** 400–600 | Ubuntu package `fonts-jetbrains-mono` |
| Fallback UI | Inter, then system sans | Only if Hanken Grotesk download fails at build time |

- Top bar text: 12px Hanken Grotesk, weight 500–600.
- Window titles: 14px Hanken Grotesk, weight 500.
- Clock in top bar: JetBrains Mono, 11px, weight 600.
- Terminal: JetBrains Mono 12px.
- Never use DejaVu Sans as a visible UI font. It is only a last
  fallback inside Plymouth (which cannot load web fonts).

## 5. Logo — S monogram

- Mark: a geometric **S** drawn as a single stroke, line width 3.5
  on a 48×48 grid, with a dot at each end (top-right, bottom-left).
  Exact path, copied from `simonos_boot_loader.html`:

  `M33 13.5H20C16.41 13.5 13.5 16.41 13.5 20C13.5 23.59 16.41 26.5 20 26.5H28C31.59 26.5 34.5 29.41 34.5 33C34.5 36.59 31.59 39.5 28 39.5H15`
  dots at `(34.5, 13.5)` r=2 and `(13.5, 39.5)` r=2.
- Tile: black rounded square (`#0f172a`, radius 25% of size) with a
  white S. Small sizes (16px menu bar): same tile, S in white,
  no dots below 24px (they vanish at small size).
- File: `theme/simon-logo.svg`. The build converts it to PNG at
  16, 48, 96, 192 and 512 px for the menu bar, dock, About, greeter
  and Plymouth.
- **The old orange bolt logo is gone.** Do not use it anywhere in
  Simon OS — not on boot, not in About, not on the dock. If a bolt
  is seen in a screenshot during testing, that is a bug: the old
  LinkVy asset leaked in.

## 6. Shape and motion

- Window radius: 16px (large windows), 12px (cards, dock icons).
- Dock icon: 40px, radius 12px.
- Desktop icon: 48px tile, radius 16px, label 11px.
- Traffic-light buttons (window close/minimise/maximise):
  red `#FF5F56`, yellow `#FFBD2E`, green `#27C93F`, 12px circles.
- Shadows: windows `0 20px 50px rgba(15,23,42,0.08)`, dock
  `0 18px 45px rgba(15,23,42,0.12)`. No heavy shadows on 3.7 GB RAM.
- Motion: xfwm4 compositor ON, window open/close fade 150 ms,
  dock zoom 150% on hover (Plank). No always-on animation, no
  animated wallpaper. Boot progress bar is the only boot animation,
  and it is Plymouth's own bar, not video.

## 7. What is deliberately NOT Simon OS

- No "Based on Ubuntu" credit on the desktop or in the installer.
  The credit lives in exactly one place: Settings → About SimonOS,
  small text "Based on Ubuntu 24.04 LTS" (trademark rule — a
  modified Ubuntu cannot be called Ubuntu; Mint / Pop!_OS do this).
- No "Xubuntu", "Ubiquity", "XFCE" or "GNOME" text anywhere the
  user can see. Package names stay in the terminal only.
- No fictional hardware. About shows the real CPU, RAM and disk
  read from the machine at runtime (AMD A9-9420, 3.7 GB RAM,
  128 GB SSD on the target laptop). The M3 Pro / 32 GB / 1 TB /
  APFS / T2 strings in the design HTML are prototype fiction and
  must never be copied into a real screen.
