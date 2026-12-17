-- This file is loaded only when useDms is enabled.
hl.window_rule({
	match = { class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$" },
	float = true,
	opaque = true,
})

local function dmsCommand(action)
	return "dms ipc call " .. action
end

return {
	start = "dms run", -- Set to false if your session already starts DMS.
	launcher = dmsCommand("launcher toggle"),
	settings = dmsCommand("settings toggle"),
	wallpaper = dmsCommand("dash toggle wallpaper"),
	power = dmsCommand("powermenu toggle"),
	lock = dmsCommand("lock lock"),
	show_bar = dmsCommand("bar reveal index 0"),
	hide_bar = dmsCommand("bar hide index 0"),
	next_track = dmsCommand("mpris next"),
	play_pause = dmsCommand("mpris playPause"),
	previous_track = dmsCommand("mpris previous"),
}
