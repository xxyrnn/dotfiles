-------------------
--- devices.lua ---
-------------------

--[[ KEYBOARD --]]

hl.config({
    input = {
        kb_layout = "us,it",
        kb_variant = "",
        kb_model = "",
        kb_options = "grp:alt_shift_toggle",
        kb_rules = "",
        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification

        touchpad = {
            natural_scroll = true
        }
    }
})

--[[ TOUCHPAD --]]

-- change workspace by swiping with 3 fingers
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

--[[ MOUSE --]]

-- EXAMPLE
-- hl.device({
--     name = "epic-mouse-v1",
--     sensitivity = -0.5
-- })
