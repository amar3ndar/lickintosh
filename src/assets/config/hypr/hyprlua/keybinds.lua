local programs = require("hyprlua/programs")

local mainMod = "SUPER"

-- Same shortcuts as Serpantinum (https://github.com/ilyamiro/serpantinum)
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(programs.terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(programs.fileManager))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd("zen-browser"))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(programs.browser))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("pavucontrol"))

hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + A", hl.dsp.global("quickshell:spotlight"))
hl.bind(mainMod .. " + C", hl.dsp.global("quickshell:clipboard"))
hl.bind(mainMod .. " + B", hl.dsp.global("quickshell:control-center"))
hl.bind(mainMod .. " + N", hl.dsp.global("quickshell:wifi"))
hl.bind(mainMod .. " + V", hl.dsp.global("quickshell:volume"))
hl.bind(mainMod .. " + M", hl.dsp.global("quickshell:dashboard"))
hl.bind(mainMod .. " + S", hl.dsp.global("quickshell:dashboard"))
hl.bind(mainMod .. " + W", hl.dsp.global("quickshell:wallpaper"))
hl.bind(mainMod .. " + H", hl.dsp.global("quickshell:settings"))
hl.bind(mainMod .. " + D", hl.dsp.global("quickshell:bar-autohide"))
hl.bind(mainMod .. " + R", hl.dsp.global("quickshell:reload"))

hl.bind(mainMod .. " + L", hl.dsp.global("lickintosh:lock"), { locked = true })
hl.bind("XF86PowerOff", hl.dsp.global("lickintosh:lock"), { locked = true })
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

-- Not in Serpantinum, kept because the keys are free
hl.bind(mainMod .. " + ALT + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(programs.terminal))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind("CTRL + " .. mainMod .. " + Q", hl.dsp.global("lickintosh:lock"))
hl.bind("ALT + " .. mainMod .. " + Escape", hl.dsp.exec_cmd("hyprctl kill"))

hl.bind("ALT + Tab", hl.dsp.global("quickshell:switcher-next"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.global("quickshell:switcher-prev"))
hl.bind(mainMod .. " + Tab", hl.dsp.window.cycle_next(), { repeating = true })
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }), { repeating = true })

local resizeStep = 50
local resizeDeltas = {
    left = { -resizeStep, 0 },
    right = { resizeStep, 0 },
    up = { 0, -resizeStep },
    down = { 0, resizeStep },
}

for _, direction in ipairs({ "left", "right", "up", "down" }) do
    local delta = resizeDeltas[direction]
    hl.bind(mainMod .. " + " .. direction, hl.dsp.focus({ direction = direction }))
    hl.bind(mainMod .. " + CTRL + " .. direction, hl.dsp.window.move({ direction = direction }))
    hl.bind(
        mainMod .. " + SHIFT + " .. direction,
        hl.dsp.window.resize({ x = delta[1], y = delta[2], relative = true }),
        { repeating = true }
    )
end

-- Screenshot and screen recording overlay. While a recording runs, Prt Sc stops it.
-- PRINT is the name Hyprland gives to the Prt Sc key.
local screenshot = [[bash "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/lickintosh/tools/screenshot/screenshot.sh"]]
hl.bind("PRINT", hl.dsp.exec_cmd(screenshot))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd(screenshot .. " --edit"))
hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd(screenshot .. " --full"))
hl.bind(mainMod .. " + SHIFT + PRINT", hl.dsp.exec_cmd(screenshot .. " --full --edit"))

for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e2 set 5%-"), { locked = true, repeating = true })

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.on("config.reloaded", function()
    hl.dispatch(hl.dsp.submap("reset"))
end)
