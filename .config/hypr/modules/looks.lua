-----------------
--- looks.lua ---
-----------------

local colors = require("modules.colors")

hl.config({
	general = {
		gaps_in = 4,
		gaps_out = 8,

		border_size = 0,
		resize_on_border = false,

		-- see https://wiki.hypr.land/Configuring/Tearing/ before you turn this on
		allow_tearing = false,

		layout = "dwindle"
	},

	decoration = {
		rounding = 0,
		rounding_power = 2,

		active_opacity = 1.0,
		inactive_opacity = 0.8,

		shadow = { enabled = false },

		blur = {
			enabled = true,
			size = 5,
			passes = 2,

			vibrancy = 0.5
		}
	},

	animations = { enabled = true },

	misc = {
		-- set to 0 or 1 to disable the anime mascot wallpapers
		force_default_wallpaper = 0,
		-- if true disables the random hyprland logo / anime girl background
		disable_hyprland_logo = true
	}
})
