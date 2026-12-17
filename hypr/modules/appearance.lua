hl.config({
	general = {
		gaps_in = 8,
		gaps_out = 18,

		border_size = 0,

		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},

		resize_on_border = true,

		allow_tearing = false,
	},

	decoration = {

		rounding = 9,
		rounding_power = 3,

		active_opacity = 1.0,
		inactive_opacity = 1.0,

		shadow = {
			enabled = true,
			range = 10,
			render_power = 2,
			color = 0xee1a1a1a,
		},

		blur = {
			enabled = true,
			size = 5,
			passes = 3,
			noise = 0,
			brightness = 0.8,
			vibrancy = 0.45,
			vibrancy_darkness = 0,
			ignore_opacity = true,
			contrast = 1.2,
		},
	},

	animations = {
		enabled = true,
	},
})

hl.config({
	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
	},
})

hl.config({
	debug = {
		vfr = true,
	},
})
