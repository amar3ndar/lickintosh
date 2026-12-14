-- Liquid glass for kitty, Nautilus and VS Code, and Android Studio if turned on (https://github.com/hyprnux/hyprglass)
-- After a Hyprland update the plugin pauses itself until rebuilt.

-- Set to true for glass Android Studio windows, then run: hyprctl reload
local android_studio_glass = false

local so = (os.getenv("HOME") or "") .. "/.local/share/hyprglass/hyprglass.so"

local f = io.open(so, "r")
if not f then return end
f:close()

hl.plugin.load(so)

if hl.plugin.hyprglass then
    local hg = hl.plugin.hyprglass

    -- Off for every window, on only where the tag below says so
    hg.config({ enabled = false, default_theme = "dark" })

    hg.preset("kitty", {
        inherits = "pomme",
        blur_strength = 2.2,
        blur_iterations = 3,
        edge_thickness_px = 34,
        refraction_strength = 3.5,
        chromatic_aberration = 0.3,
        fresnel_strength = 0.3,
        specular_strength = 0.7,
        bevel_strength = 0.9,
        bevel_size = 3,
        dark = { brightness = 0.95, contrast = 1.0, saturation = 1.45, tint_color = 0x10101414 },
    })

    for _, class in ipairs({ "^kitty$", "^org\\.gnome\\.Nautilus$", "^com\\.microsoft\\.VSCode$" }) do
        hl.window_rule({ match = { class = class }, tag = "+hyprglass_enabled" })
        hl.window_rule({ match = { class = class }, tag = "+hyprglass_preset_kitty" })
    end

    -- Android Studio paints a solid black window, so the whole window is made see-through, text included.
    -- The glass is brighter to make up for it. opacity: higher is easier to read, lower is clearer.
    if android_studio_glass then
        hg.preset("studio", {
            inherits = "kitty",
            dark = { brightness = 1.6, contrast = 1.0, saturation = 1.45, tint_color = 0x10101414 },
        })
        local studio = { class = "^jetbrains-studio$" }
        hl.window_rule({ match = studio, opacity = "0.8 0.8" })
        hl.window_rule({ match = studio, tag = "+hyprglass_enabled" })
        hl.window_rule({ match = studio, tag = "+hyprglass_preset_studio" })
    end
end
