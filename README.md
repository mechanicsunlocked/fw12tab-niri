# fw12tab-niri

KDE-style **tablet mode** for the **Framework Laptop 12** on the
[niri](https://github.com/YaLTeR/niri) Wayland compositor:

- 🔄 **Auto-rotation** — event-driven via `iio-sensor-proxy`, applied with
  `niri msg output … transform`. ~0 % idle CPU; only rotates in tablet mode.
- 🧭 **Real tablet detection** — reads the EC `SW_TABLET_MODE` switch
  (ACPI `INT33D3` / gpio-keys), the same signal GNOME/Windows gate on. Fully
  event-driven: no polling, survives suspend/resume.
- ⌨️ **Automatic on-screen keyboard** — [squeekboard](https://gitlab.gnome.org/World/Phosh/squeekboard),
  an **input-method-v2** keyboard. Tap any text box or search field and it
  **appears automatically**; it **hides** when the field loses focus. **No
  button.** Flip back to laptop mode and the keyboard is gone entirely.
- 🖥️ **Terminals too** — terminals don't speak `text-input-v3`, so a focus
  watcher force-shows the keyboard whenever a terminal window is focused in
  tablet mode (via squeekboard's DBus `SetVisible`).

This is the niri-native sibling of [fw12tab](https://github.com/mechanicsunlocked/fw12tab)
(Hyprland). It is **not** a port: rotation is driven through `niri msg`, and the
manual toggle-button keyboard is replaced by an input-method keyboard that
shows/hides itself from compositor text-input focus — the KDE/GNOME behaviour.

## Why squeekboard (and not the Plasma / fw12tab keyboard)

The "tap a text field → keyboard appears" behaviour requires the keyboard to be
a Wayland **input-method-v2** client, so the compositor can tell it when an
editable field gains/loses focus. niri implements `zwp_input_method_manager_v2`
and `zwp_text_input_manager_v3`.

- **Plasma's `plasma-keyboard`** uses the older `zwp_input_method_v1` (provided
  by KWin). niri does not implement v1, so it cannot bind under niri.
- **fw12tab's `oskbd`** is a `virtual_keyboard_v1` keyboard toggled by a button —
  it has no concept of text-field focus.
- **squeekboard** is input-method-v2, auto-shows/hides, and exposes a DBus
  `SetVisible` we use for the terminal fallback. Swap in another input-method-v2
  keyboard (e.g. `maliit-keyboard`) by editing `_kbd_start` if you prefer.

## How it works

| Piece          | Command                    | Runs as            |
|----------------|----------------------------|--------------------|
| Rotation daemon| `fw12tab-niri autorotate`  | `spawn-at-startup` |
| Tablet watcher | `fw12tab-niri tablet-watch`| `spawn-at-startup` |
| Terminal OSK   | `fw12tab-niri focus-watch` | `spawn-at-startup` |
| Rotation toggle| `fw12tab-niri rotate-toggle`| keybind (Mod+R)   |
| Keyboard toggle| `fw12tab-niri kbd-toggle`  | keybind (optional) |

`tablet-watch` owns the keyboard lifecycle: entering tablet mode starts
squeekboard and applies the current rotation; leaving it kills squeekboard and
returns to landscape — so the keyboard can never appear in laptop mode.

## Install

### From source
```bash
git clone https://github.com/mechanicsunlocked/fw12tab-niri && cd fw12tab-niri
./install.sh            # deps + build + tablet-switch service + initramfs
fw12tab-niri setup      # append spawn-at-startup lines to ~/.config/niri/config.kdl
```
Add yourself to the `input` group if `install.sh` says so, then **log out/in**.
Re-login to niri (or start the daemons manually — see the end of `setup`).

### AUR (PKGBUILD included)
```bash
makepkg -si             # builds fw12tab-niri-git
sudo systemctl enable --now fw12tab-niri-tablet-switch.service
fw12tab-niri setup
```

## Usage

| Action                         | Result                                   |
|--------------------------------|------------------------------------------|
| Fold into tablet posture       | Keyboard armed; screen auto-rotates      |
| Tap a search/text box          | Keyboard appears automatically           |
| Move focus off the field       | Keyboard hides                           |
| Focus a terminal (tablet mode) | Keyboard force-shown (focus-watch)       |
| Unfold to laptop               | Keyboard gone; screen back to landscape  |
| `Mod+R`                        | Toggle auto-rotation on/off              |

## Configuration

| Variable            | Default                          | Meaning                                  |
|---------------------|----------------------------------|------------------------------------------|
| `FW12TAB_TERMINALS` | `Alacritty foot kitty ghostty …` | app_ids force-shown by `focus-watch`     |
| `FW12TAB_DEBUG`     | `0`                              | `1` = log to stderr                      |
| `FW12TAB_STATE`     | `~/.config/fw12tab-niri/rotation-enabled` | rotation master-switch file     |

**Rotation comes out mirrored / reversed?** Swap `90` and `270` in
`_transform()` in `bin/fw12tab-niri` (panel mounting differs between units).

## Debugging
```bash
fw12tab-niri doctor                       # deps, sensor, daemons, wiring, group
FW12TAB_DEBUG=1 fw12tab-niri autorotate    # watch orientation events live
FW12TAB_DEBUG=1 fw12tab-niri focus-watch    # watch focus -> keyboard decisions
busctl --user get-property sm.puri.OSK0 /sm/puri/OSK0 sm.puri.OSK0 Visible
niri msg --json event-stream               # raw window/focus events
```

## Requirements
Framework Laptop 12 (cros-ec hinge sensor + `SW_TABLET_MODE` switch + touchscreen),
niri, Wayland. Deps: `bash iio-sensor-proxy jq squeekboard libnotify niri`.

## License
MIT © 2026 Sven Mathieu
