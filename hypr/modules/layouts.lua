hl.config({ general = { layout = "dwindle" } })

hl.config({
	dwindle = {
		preserve_split = true,
		smart_resizing = true,
		default_split_ratio = 1.0,
	},
})

hl.config({
	master = {
		new_status = "slave",
	},
})

hl.config({
	scrolling = {
		fullscreen_on_one_column = true,
		column_width = 0.5,
		direction = "right",
		follow_focus = true,
		follow_min_visible = 0,
		focus_fit_method = 1,
		wrap_swapcol = false,
	},
})
