# Keybindings

**Alt** is the main modifier. **0 selects workspace 10.** Letter keys use the first configured keyboard layout. Rows naming programs require those external commands. Customize them in [settings.lua](settings.lua). A command set to `false` leaves its shortcut unbound.

## Applications

| Keybinding | Default action | External program |
|---|---|---|
| Left Super | Open launcher | Fuzzel or DMS |
| Alt + W | Open terminal | Kitty |
| Alt + E | Open file manager | Kitty and Yazi |
| Alt + Shift + E | Open secondary terminal | Ghostty |
| Alt + Shift + F | Open browser | Firefox |
| Alt + Shift + W | Open editor | Ghostty and Neovim |
| Alt + M | Confirm logout, default to cancel | Zenity and hyprshutdown or hyprctl |

## Window Management

| Keybinding | Action |
|---|---|
| Alt + Arrow keys | Focus in that direction |
| Alt + Shift + Left / Right | Swap adjacent windows in Dwindle and Master or columns in Scrolling |
| Alt + Shift + Up / Down | Swap with the window above / below, within the same column in Scrolling. At the edge, move to the previous / next workspace and follow |
| Alt + Shift + Arrow keys while floating | Move by 80 logical pixels within the monitor without switching workspaces |
| Alt + Ctrl + Arrow keys | Resize in 80-pixel steps or adjust a Scrolling column by 0.12 horizontally |
| Alt + A | Swap right, then try left if the first swap fails |
| Alt + S | Swap down, then try up if the first swap fails |
| Alt + Left mouse drag | Move |
| Alt + Right mouse drag | Resize |
| Alt + V | Toggle fullscreen |
| Alt + P | Toggle pseudotiling |
| Alt + Q | Request normal close of the focused window |

Each press of Alt + Shift + Up / Down moves a tiled window one position. Press again at the top or bottom to cross the workspace boundary. Horizontal movement never changes workspaces. Group transfers skip the local swaps.

## Workspaces

| Keybinding | Action |
|---|---|
| Alt + 1–0 | Switch to workspace 1–10 |
| Alt + Shift + 1–0 | Move the active unpinned window to workspace 1–10 and follow |
| Alt + Tab | Focus the next existing workspace |
| Alt + T | Toggle the special workspace named magic |
| Alt + Shift + T | Send the active window to magic without following |

## Layout Management

| Keybinding | Action |
|---|---|
| Alt + D | Toggle Dwindle and Scrolling, or return from Master to Dwindle |
| Alt + Ctrl + D | Select Master on the current workspace |
| Alt + O | Dwindle – toggle split orientation |
| Alt + Shift + A | Dwindle – swap split branches |
| Alt + Shift + S | Dwindle – rotate split by 90° |
| Alt + X | Dwindle – move to the root of the tree |
| Alt + Comma / Period | Scrolling – move back / forward one column |

## Floating Mode

| Keybinding | Action |
|---|---|
| Alt + B | Toggle an individual window outside workspace mode. Center it when floating |
| Alt + F | Toggle floating mode for the current workspace, including an empty one |

## Group Operations

| Keybinding | Action |
|---|---|
| Alt + Ctrl + Shift + 1–0 | Move eligible windows from the current workspace to workspace 1–10 and follow once |
| Alt + Ctrl + Shift + Up / Down | Move eligible windows to the previous / next workspace on this monitor and follow once |
| Alt + Shift + Q | Request close on the current workspace only |
| Alt + Ctrl + Shift + Q | Request close across all workspaces, including special workspaces |
| Alt + Ctrl + Shift + Enter | Confirm the pending close within three seconds |

Adjacent workspace moves use `r-1` and `r+1`, including empty workspaces. Use Ctrl for group moves. Alt + Shift + Q starts a close request.

Pinned windows are excluded. Switching workspaces or letting the timer expire cancels the request. New windows are excluded from the original selection.

## Screenshots and Recording

| Keybinding | Action | External program |
|---|---|---|
| Print | Capture an output | Hyprshot |
| Alt + Print | Capture a window | Hyprshot |
| Shift + Print | Capture a region | Hyprshot |
| Alt + Shift + R | Start or stop recording | [record-screen](record-screen) and its [dependencies](../README.md#optional-dependencies) |

## Multimedia

These shortcuts remain available while locked. Only volume and brightness repeat when held.

| Keybinding | Action | External program |
|---|---|---|
| XF86AudioRaiseVolume / XF86AudioLowerVolume | Change volume by 5%, capped at 100% | wpctl |
| XF86AudioMute | Toggle speaker mute | wpctl |
| XF86AudioMicMute | Toggle microphone mute | wpctl |
| XF86MonBrightnessUp / XF86MonBrightnessDown | Increase / decrease brightness | brightnessctl |
| XF86AudioNext / XF86AudioPrev | Next / previous track | playerctl or DMS |
| XF86AudioPlay / XF86AudioPause | Toggle playback | playerctl or DMS |

## Optional Shell Integration

These six shortcuts are unbound in the standalone defaults. Enable [DMS](integrations/dms.lua) or assign individual commands in the standalone desktop table. DMS also replaces the launcher and playerctl commands on the existing keys.

| Keybinding | DMS action | Standalone command field |
|---|---|---|
| Alt + Space | Toggle settings | `settings` |
| Alt + R | Toggle wallpaper browser | `wallpaper` |
| Alt + Esc | Toggle power menu | `power` |
| Alt + N | Lock the session | `lock` |
| Alt + H | Reveal bar 0 | `show_bar` |
| Alt + G | Hide bar 0 | `hide_bar` |

## Gestures

| Gesture | Action |
|---|---|
| Three-finger vertical swipe | Switch workspaces |
| Three-finger horizontal swipe | Scroll the Scrolling layout |
