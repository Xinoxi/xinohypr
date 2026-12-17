local keyboard = require("settings").keyboard

hl.config({
	binds = { window_direction_monitor_fallback = false },
	input = {
		kb_layout = keyboard.layout,
		resolve_binds_by_sym = false,
		kb_variant = keyboard.variant,
		kb_model = "",
		kb_options = keyboard.options,
		kb_rules = "",

		follow_mouse = 1,
		sensitivity = 0.85,

		touchpad = {
			disable_while_typing = false,
			natural_scroll = true,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "vertical",
	action = "workspace",
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "scroll_move",
})
