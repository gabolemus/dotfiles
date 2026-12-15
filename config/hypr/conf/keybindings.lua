local utils = require("conf.utils.utils")
-- require("scripts.set_wallpaper")

---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "kitty"
local browser =
	"brave-origin --disable-features=WaylandWpColorManagerV1 --ozone-platform=wayland --enable-features=UseOzonePlatform"
local fileManager = "nemo"
local menu = "walker-qt"
local menu_windows_provider = " --provider windows"
local displaySettings = "nwg-displays"

local mainMod = "SUPER" -- Sets the "Windows" key as main modifier

---------------------
---- KEYBINDINGS ----
---------------------

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(
	mainMod .. " + CTRL + SHIFT + Q",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd(menu .. menu_windows_provider))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(displaySettings))
hl.bind(mainMod .. " + CTRL + SHIFT + F", hl.dsp.exec_cmd("fsearch"))
hl.bind("ALT + SPACE", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + CTRL + SHIFT + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + XF86PowerOff", hl.dsp.exec_cmd("wlogout"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("env LD_PRELOAD=/usr/lib/spotify-adblock.so spotify --uri=%U"))
hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m region"))

-- Window Management
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))

-- Clipboard managements
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("walker-qt -p clipboard"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("cliphist wipe"))

-- Dictionary definitions
-- hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/define-selection.sh"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("walker-qt -p dictionary"))

-- Change layouts
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + M", hl.dsp.layout("togglesplit")) -- dwindle only

-- Helpful scripts
hl.bind(mainMod .. " + V", utils.vpn.toggle)
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("mullvad-vpn"))
hl.bind(mainMod .. " + O", utils.window_opacity.toggle)

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Moving windows
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.swap({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false })) -- Move but don't follow
	hl.bind(mainMod .. " + CTRL + SHIFT + " .. key, hl.dsp.window.move({ workspace = i })) -- Move and follow
end

-- Window resizing
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- -- Example special workspace (scratchpad)
-- hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
-- hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Keyboard backlight
-- TODO: find out how to do this

-- Volume
hl.bind("XF86AudioRaiseVolume", utils.vol.increase_volume)
hl.bind("XF86AudioLowerVolume", utils.vol.decrease_volume)
hl.bind("XF86AudioMicMute", utils.vol.toggle_mic)
hl.bind("XF86AudioMute", utils.vol.toggle_mute)

-- Screen brightness
hl.bind("XF86MonBrightnessUp", utils.brightness.increase_brightness)
hl.bind("XF86MonBrightnessDown", utils.brightness.decrease_brightness)

-- Waybar
hl.bind(mainMod .. " + W", utils.waybar.toggle)
hl.bind(mainMod .. " + SHIFT + W", utils.waybar.reload)

-- Hyprpaper (Wallpapers)
hl.bind(mainMod .. " + CTRL + SHIFT + W", utils.wallpaper.set_random)

-- Requires playerctl
-- TODO: replace the keybinds to other keys
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
