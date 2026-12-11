---------------------
--- autostart.lua ---
---------------------

hl.on("hyprland.start", function()
    -- wifi tray icon
    -- hl.exec_cmd("nm-applet")

    -- bluetooth tray icon
    -- hl.exec_cmd("blueman-applet")

    -- wallpaper
    hl.exec_cmd("awww-daemon")

    -- status bar (quickshell)
    hl.exec_cmd("qs -c $(cat ~/.config/themes/current_theme)")

    -- hyprland plugins
    -- hl.exec_cmd("hyprpm reload")

    -- password prompts
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

    -- auto-mount removable media
    hl.exec_cmd("udiskie")

    -- GTK theme
    hl.exec_cmd("nwg-look -a")

    -- wleave
    -- faster startup at the cost of running in background
    -- hl.exec_cmd("wleave --service")
end)
