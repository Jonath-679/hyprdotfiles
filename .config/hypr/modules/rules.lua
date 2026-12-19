--- ~/.config/hypr/modules/rules.lua

local window_sizes = {
    default = "1280 720",
    compact = "432 768",
}

local function float_app(opts)
    local match = {class=opts.class}
    if opts.title then
        match.title = opts.title
    end
    hl.window_rule({
        name = opts.name or (opts.class .. "-rule"),
        match = match,
        float = true,
        center = true,
        size = opts.size or window_sizes.default,
    })
end

--- Floating apps
local floating_apps = {
    {class="^(xdg-desktop-portal-gtk)$", size=window_sizes.default},
    {class="^(nwg-look)$", size=window_sizes.default},
    {class="^(qt6ct)$", size=window_sizes.default},
    {class="^(xarchiver)$", size=window_sizes.default},
    {class="^(mpv)$", size=window_sizes.default},
    {class="^(DesktopEditors)$", size=window_sizes.default},
    {class="^(blueman-manager)$", size=window_sizes.default},
    {class="^(org.localsend.localsend_app)$", size=window_sizes.default},
    {class="^(org.gnome.Loupe)$", size=window_sizes.default},
    {class="^(org.gnome.Papers)$", size=window_sizes.default},
    {class="^(org.pulseaudio.pavucontrol)$", size=window_sizes.default},
    {class="^(waypaper)$", size=window_sizes.compact, name="waypaper-rule"},
    {class="^(org.gnome.Calculator)$", size=window_sizes.compact, name="calc-rule"},
}

for _, app in ipairs(floating_apps) do
    float_app(app)
end

--- Float Thunar secondary windows/dialogs, keep main file manager window tiled
hl.window_rule({
    name = "thunar-secondary-float",
    match = {class="^[Tt]hunar$", title="negative:^.* - [Tt]hunar$"},
    float = true,
    center = true,
})

--- App-specific rules
hl.window_rule({name="geometry-dash-fullscreen", match={title="^(Geometry Dash)$"}, fullscreen=true})
hl.window_rule({name="nvim-opacity", match={title="nvim"}, opacity=0.9})
hl.window_rule({name="pocket-terminal", match={class="^(pocket-terminal)$"}, float=true, center=true, size="1280 720", workspace="special:magic silent"})

--- Opacity (floating windows are fully opaque by default; keep terminal transparency)
hl.window_rule({name="float-opaque", match={float=true}, opacity="1.0 override"})
hl.window_rule({name="float-terminal-opacity", match={float=true, class="^(kitty|pocket-terminal)$"}, opacity="0.85 override"})

--- Layer rules
hl.layer_rule({name="no-anim-selection", match={namespace="selection"}, no_anim=true}) -- hyprshot
hl.layer_rule({name="rofi-dim-around", match={namespace="^(rofi)$"}, dim_around=true})

--- Prevent applications from forcing their windows to maximize (by sending a request to Hyprland)
hl.window_rule({
    name = "suppress-maximize-events",
    match = {class=".*"},
    suppress_event = "maximize",
})

--- Fix some dragging issues with XWayland
hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

