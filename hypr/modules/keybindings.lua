local windowManagement = require("modules.window_management")
local floatingMode = require("modules.floating_mode")
local workspaces = require("modules.workspaces")
local settings = require("settings")
local commands, desktop = settings.commands, settings.desktop
local dispatchers = hl.dsp
local mainModifier = "ALT"

local function bindAlt(keyCombination, action, options)
	hl.bind(mainModifier .. " + " .. keyCombination, action, options)
end

local function bindCommand(keyCombination, command, options)
	if command and command ~= "" then
		hl.bind(keyCombination, dispatchers.exec_cmd(command), options)
	end
end

local function bindAltCommand(keyCombination, command, options)
	bindCommand(mainModifier .. " + " .. keyCombination, command, options)
end

bindAltCommand("W", commands.terminal)
bindAltCommand("E", commands.file_manager)
bindAltCommand("SHIFT + E", commands.second_terminal)
bindAltCommand("SHIFT + F", commands.browser)
bindAltCommand("SHIFT + W", commands.editor)

bindCommand("SUPER_L", desktop.launcher)
bindAltCommand("SPACE", desktop.settings)
bindAltCommand("R", desktop.wallpaper)
bindAltCommand("ESCAPE", desktop.power)
bindAltCommand("N", desktop.lock)
bindAltCommand("H", desktop.show_bar)
bindAltCommand("G", desktop.hide_bar)
bindAlt("M", dispatchers.exec_cmd([[if ! command -v zenity >/dev/null; then
	notify-send "Hyprland" "Zenity is unavailable. Logout cancelled."
	exit 1
fi
zenity --question --default-cancel --text='End the Hyprland session?' &&
if command -v hyprshutdown >/dev/null; then hyprshutdown; else hyprctl dispatch 'hl.dsp.exit()'; fi]]))

bindAlt("Q", dispatchers.window.close())
bindAlt("SHIFT + Q", function() workspaces.requestClose(false) end)
bindAlt("CTRL + SHIFT + Q", function() workspaces.requestClose(true) end)
bindAlt("CTRL + SHIFT + Return", workspaces.confirmClose)
bindAlt("V", dispatchers.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
bindAlt("B", floatingMode.toggleWindow)
bindAlt("F", floatingMode.toggleWorkspace)
bindAlt("D", function() workspaces.switchLayout(false) end)
bindAlt("CTRL + D", function() workspaces.switchLayout(true) end)
bindAlt("A", function() windowManagement.swapAlongAxis("right", "left") end)
bindAlt("S", function() windowManagement.swapAlongAxis("down", "up") end)
bindAlt("P", dispatchers.window.pseudo())
bindAlt("O", function() windowManagement.runLayoutCommand("dwindle", "togglesplit") end)
bindAlt("SHIFT + A", function() windowManagement.runLayoutCommand("dwindle", "swapsplit") end)
bindAlt("SHIFT + S", function() windowManagement.runLayoutCommand("dwindle", "rotatesplit 90") end)
bindAlt("X", function() windowManagement.runLayoutCommand("dwindle", "movetoroot") end)
bindAlt("period", function() windowManagement.runLayoutCommand("scrolling", "move +col") end)
bindAlt("comma", function() windowManagement.runLayoutCommand("scrolling", "move -col") end)

local directions = {
	left = { -1, 0 },
	right = { 1, 0 },
	up = { 0, -1 },
	down = { 0, 1 },
}

for direction, delta in pairs(directions) do
	bindAlt(direction, dispatchers.focus({ direction = direction }))
	bindAlt("SHIFT + " .. direction, function()
		windowManagement.handleArrow("move", direction, delta[1], delta[2])
	end)
	bindAlt("CTRL + " .. direction, function()
		windowManagement.handleArrow("resize", direction, delta[1], delta[2])
	end, { repeating = true })
end

bindAlt("CTRL + SHIFT + up", function() workspaces.moveWindows("r-1", true) end)
bindAlt("CTRL + SHIFT + down", function() workspaces.moveWindows("r+1", true) end)

for workspaceId = 1, 10 do
	local numberKey = tostring(workspaceId % 10)
	bindAlt(numberKey, dispatchers.focus({ workspace = workspaceId }))
	bindAlt("SHIFT + " .. numberKey, function()
		workspaces.moveWindows(workspaceId, false)
	end)
	bindAlt("CTRL + SHIFT + " .. numberKey, function()
		workspaces.moveWindows(workspaceId, true)
	end)
end

bindAlt("TAB", dispatchers.focus({ workspace = "e+1" }))
bindAlt("T", dispatchers.workspace.toggle_special("magic"))
bindAlt("SHIFT + T", dispatchers.window.move({ workspace = "special:magic", follow = false }))
bindAlt("mouse:272", dispatchers.window.drag(), { mouse = true })
bindAlt("mouse:273", dispatchers.window.resize(), { mouse = true })

local lockedOptions = { locked = true }
local repeatOptions = { locked = true, repeating = true }
bindCommand("XF86AudioRaiseVolume", commands.volume_up, repeatOptions)
bindCommand("XF86AudioLowerVolume", commands.volume_down, repeatOptions)
bindCommand("XF86AudioMute", commands.mute, lockedOptions)
bindCommand("XF86AudioMicMute", commands.mic_mute, lockedOptions)
bindCommand("XF86MonBrightnessUp", commands.brighter, repeatOptions)
bindCommand("XF86MonBrightnessDown", commands.dimmer, repeatOptions)
bindCommand("XF86AudioNext", desktop.next_track, lockedOptions)
bindCommand("XF86AudioPause", desktop.play_pause, lockedOptions)
bindCommand("XF86AudioPlay", desktop.play_pause, lockedOptions)
bindCommand("XF86AudioPrev", desktop.previous_track, lockedOptions)

bindAltCommand("PRINT", commands.shot_window)
bindCommand("PRINT", commands.shot_output)
bindCommand("SHIFT + PRINT", commands.shot_region)
bindAltCommand("SHIFT + R", commands.record, { description = "Toggle screen recording" })
