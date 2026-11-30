-------------------
--- layouts.lua ---
-------------------

hl.config({
	dwindle = {
		force_split = 0,
		preserve_split = true,
		smart_split = false,
		smart_resizing = true,
		permanent_direction_override = false,
		split_width_multiplier = 1.0,
		use_active_for_splits = true,
		default_split_ratio = 1.0,
		split_bias = 0,
		precise_mouse_move = false,
	},

	
	master = {
		new_status = "master",
	},
	
	scrolling = {
		fullscreen_on_one_column = true,
		column_width = 0.5,
		direction = "right",
		focus_fit_method = 1,
		explicit_column_widths = "0.333, 0.5, 0.667, 1.0",
		follow_focus = true
	}
})
