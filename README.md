<p align="center">
  <img src="hypr/git-element/xinohypr.svg" width="650" alt="XinoHypr">
</p>

<h3 align="center">
  My Hyprland configuration, written in Lua.
</h3>

<p align="center">
  <a href="#features">Features</a> ·
  <a href="#installation">Installation</a> ·
  <a href="hypr/KEYBINDINGS.md">Keybindings</a>
</p>

---

## About

XinoHypr is my personal Hyprland configuration written in Lua, focused on consistent keyboard-driven window management across different layouts.

## Features

- Native Lua configuration
- Modular architecture
- Adaptive window management
- Dwindle, Scrolling and Master layouts
- Per-workspace floating mode
- Unified keybindings
- Optional DMS integration├── README.md
- Screen recording

## Requirements

- Hyprland 0.57.2

### Optional dependencies

| Package | Purpose |
|---|---|
| `kitty` | Terminal |
| `ghostty` | Alternative terminal |
| `yazi` | File manager |
| `firefox` | Web browser |
| `neovim` | Text editor |
| `fuzzel` | Application launcher |
| `playerctl` | Media controls |
| `brightnessctl` | Brightness controls |
| `wireplumber` | Audio controls |
| `zenity` | Confirmation dialogs |
| `hyprshot` | Screenshots |
| `wf-recorder` | Screen recording |
| `pactl` | Audio recording |
| `flock` | Recording process locking |
| `notify-send` | Notifications |
| `dms` | Optional desktop shell integration |

## Installation

Clone the repository:

```bash
git clone https://github.com/Xinoxi/XinoHypr.git
cd XinoHypr
```

Back up your existing Hyprland configuration:

```bash
mkdir -p ~/.config

if [ -d ~/.config/hypr ]; then
    mv ~/.config/hypr ~/.config/hypr-backup-$(date +%Y%m%d-%H%M%S)
fi
```

Install XinoHypr:

```bash
cp -av hypr ~/.config/
```

Verify the configuration:

```bash
Hyprland --verify-config
```

If there are no errors, reload Hyprland:

```bash
hyprctl reload
hyprctl configerrors
```

## Configuration

User-specific settings are located in `settings.lua`.

```bash
nano ~/.config/hypr/settings.lua
```

The configuration allows you to customize:

- Keyboard layouts
- Keyboard layout switching
- Monitors
- Default applications
- Desktop shell integration
- External commands

### Keyboard layout

For example, to use English and Ukrainian layouts with Caps Lock switching:

```lua
keyboard = {
    layout = "us,ua",
    variant = "",
    options = "grp:caps_toggle",
},
```

DMS is optional and disabled by default.

To enable it, change the following variable in `settings.lua`:

```lua
local useDms = true
```

## Keybindings

The main modifier is `Alt`.

| Keybinding | Action |
|---|---|
| Alt + Arrow keys | Focus window |
| Alt + Shift + Arrow keys | Move window |
| Alt + Ctrl + Arrow keys | Resize window |
| Alt + 1–0 | Switch workspace |
| Alt + Shift + 1–0 | Move active window to workspace |
| Alt + Ctrl + Shift + 1–0 | Move all eligible windows to workspace |
| Alt + D | Toggle Dwindle / Scrolling |
| Alt + Ctrl + D | Switch to Master |
| Alt + F | Toggle floating workspace |
| Alt + B | Toggle floating window |
| Alt + Q | Close active window |

The `0` key corresponds to workspace 10.

See [KEYBINDINGS.md](hypr/KEYBINDINGS.md) for the complete list.

## Project structure

```text
XinoHypr/
├── README.md
└── hypr/
    ├── git-element/
    │   ├── xinohypr.svg
    │   └── xinohypr.txt
    ├── integrations/
    │   └── dms.lua
    ├── modules/
    │   ├── animations.lua
    │   ├── appearance.lua
    │   ├── autostart.lua
    │   ├── environment.lua
    │   ├── floating_mode.lua
    │   ├── input.lua
    │   ├── keybindings.lua
    │   ├── layouts.lua
    │   ├── window_management.lua
    │   ├── windowrules.lua
    │   └── workspaces.lua
    ├── hyprland.lua
    ├── settings.lua
    ├── record-screen
    ├── KEYBINDINGS.md
    └── LICENSE
```

## Known limitations

- Compatibility with Hyprland versions other than 0.57.2 has not been verified.
- Some keybindings require optional external applications.
- Screen locking requires a configured external command or DMS.
- Returning from floating mode may change the original Dwindle split tree.
- Full interactive testing of the portable configuration is still pending.
