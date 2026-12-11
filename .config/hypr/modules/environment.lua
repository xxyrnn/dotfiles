-----------------------
--- environment.lua ---
-----------------------

--[[ GENERIC --]]

--[[ CURSOR --]]

hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")

hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", "24")

--[[ GTK --]]

hl.env("GSK_RENDERER", "gl") -- vulkan for GTK does not work on wayland

--[[ QT --]]

hl.env("QT_QPA_PLATFORMTHEME", "gtk3") -- set Qt theme to follow GTK3 theme
hl.env("QT_WAYLAND_DECORATION", "adwaita") -- use GTK-like decorations for Qt
