local useDms = false

-- Set a command to false to leave its shortcut unbound.
local desktop = {
	launcher = "fuzzel",
	settings = false,
	wallpaper = false,
	power = false,
	lock = false,
	show_bar = false,
	hide_bar = false,
	next_track = "playerctl next",
	play_pause = "playerctl play-pause",
	previous_track = "playerctl previous",
}

if useDms then
	desktop = require("integrations.dms")
end

return {
	desktop = desktop,
	autostart = {},
	keyboard = {
		layout = "us", -- Example: "us,ua,de"
		variant = "",
		options = "", -- Example: "grp:caps_toggle" -- my option
	},
	cursor_size = 24,
	monitors = {
		{ output = "", mode = "preferred", position = "auto", scale = "auto" },
	},
	commands = {
		terminal = "kitty",
		file_manager = "kitty --title=yazi -e yazi",
		second_terminal = "ghostty",
		browser = "firefox",
		editor = "ghostty --title=nvim -e nvim",
		volume_up = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+",
		volume_down = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",
		mute = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
		mic_mute = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",
		brighter = "brightnessctl -e4 -n2 set 5%+",
		dimmer = "brightnessctl -e4 -n2 set 5%-",
		shot_window = "hyprshot -m window",
		shot_output = "hyprshot -m output",
		shot_region = "hyprshot -m region",
		record = '"${XDG_CONFIG_HOME:-$HOME/.config}/hypr/record-screen"',
	},
}
