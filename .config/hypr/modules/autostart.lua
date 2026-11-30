---------------------
--- autostart.lua ---
---------------------

hl.on("hyprland.start", function()
	-- wifi tray icon
	hl.exec_cmd("nm-applet")

	-- bluetooth tray icon
	hl.exec_cmd("blueman-applet")

	-- notification daemon
	-- hl.exec_cmd("dunst")
	-- notification center with integrated daemon
	-- hl.exec_cmd("swaync")

	-- wallpaper
	hl.exec_cmd("awww-daemon")

	-- status bar (waybar)
	-- hl.exec_cmd("waybar")

	-- status bar (quickshell)
	hl.exec_cmd("qs -c $(cat ~/.config/themes/current_theme)")

	-- reduce brightness or lock screen when idle
	-- hl.exec_cmd("hypridle")

	-- hyprland plugins
	hl.exec_cmd("hyprpm reload")

	-- box for password prompt
	hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

	-- auto-mount removable media
	hl.exec_cmd("udiskie")

	-- GTK theme
	hl.exec_cmd("nwg-look -a")
end)
