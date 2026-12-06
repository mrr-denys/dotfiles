-- layer rules (waybar frosted glass)
-- added by the rice port; safe to edit

hl.layer_rule({
    match = { namespace = "waybar" },
    blur = true,
    ignore_alpha = 0.1,
})

hl.layer_rule({
    match = { namespace = "sass" },
    blur = true,
    ignore_alpha = 0.1,
})
