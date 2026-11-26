-- Hyprland (Lua)

require("monitors")
require("noctalia.noctalia-colors")

-- ── Variables ───────────────────────────────────────────────────────────
local ipc = "noctalia msg "
local term = "foot "
local filemanager = term .. "yazicd "
local editor = term .. "nvim "

-- ── Monitors ────────────────────────────────────────────────────────────
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })

-- ── Config ──────────────────────────────────────────────────────────────
hl.config({
	general = {
		border_size = 1,
		gaps_in = 3,
		gaps_out = 3,
		layout = "dwindle",
		extend_border_grab_area = true,
		hover_icon_on_border = true,
		resize_on_border = true,
	},

	input = {
		kb_layout = "fr",
		kb_options = "caps:shiftlock",
		numlock_by_default = true,
		repeat_rate = 100,
		repeat_delay = 300,
		natural_scroll = false,
		follow_mouse = 1,
		mouse_refocus = true,
		float_switch_override_focus = 1,
		touchpad = {
			disable_while_typing = false,
			natural_scroll = true,
			scroll_factor = 1.0,
			tap_to_click = true,
			tap_and_drag = true,
		},
	},

	dwindle = {
		preserve_split = true,
		smart_split = false,
		smart_resizing = true,
		force_split = 0,
	},

	animations = {
		workspace_wraparound = true,
	},

	cursor = {
		inactive_timeout = 5,
	},

	decoration = {
		rounding = 5,
		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			new_optimizations = true,
		},
	},

	misc = {
		enable_swallow = true,
		swallow_regex = "^(foot|footclient)$",
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		vrr = 0,
		focus_on_activate = true,
		on_focus_under_fullscreen = 1,
		mouse_move_focuses_monitor = true,
		animate_manual_resizes = true,
		animate_mouse_windowdragging = true,
		key_press_enables_dpms = true,
		mouse_move_enables_dpms = true,
	},

	layers = {
		layers_hog_keyboard_focus = true,
	},

	gestures = {
		workspace_swipe_touch = true,
		workspace_swipe_cancel_ratio = 0.2,
	},
})

hl.device({ name = "e-signal/a-one-usb-gaming-mouse", sensitivity = -0.50 })

-- ── Animations ──────────────────────────────────────────────────────────
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 1, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1, bezier = "default", style = "popin 80%" })
for _, leaf in ipairs({ "border", "borderangle", "fade", "workspaces" }) do
	hl.animation({ leaf = leaf, enabled = true, speed = 1, bezier = "default" })
end

-- ── Rules ───────────────────────────────────────────────────────────────
hl.layer_rule({
	name = "noctalia",
	match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
	no_anim = true,
	ignore_alpha = 0.5,
	blur = true,
	blur_popups = true,
})

for i = 1, 5 do
	hl.workspace_rule({ workspace = tostring(i), persistent = true })
end

hl.window_rule({
	name = "float-utilities",
	match = { class = "^(org\\.pulseaudio\\.pavucontrol|nm-connection-editor|\\.?blueman-manager.*|Bitwarden)$" },
	float = true,
})
hl.window_rule({
	name = "float-dialogs",
	match = { title = "^(Open File|Save File|Open Folder|Save As|Choose.*)$" },
	float = true,
})
hl.window_rule({ name = "idle-inhibit-media", match = { class = "^(librewolf|mpv)$" }, idle_inhibit = "fullscreen" })
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })

hl.window_rule({ name = "signal-workspace", match = { initial_class = "signal" }, workspace = 9 })
hl.window_rule({ name = "thunderbird-workspace", match = { initial_class = "thunderbird" }, workspace = 8 })

-- ── Autostart ───────────────────────────────────────────────────────────
hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent") -- every reload

hl.on("hyprland.start", function() -- startup only
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("noctalia")
	hl.exec_cmd("squeekboard")
	hl.exec_cmd("iio-hyprland")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("handy --start-hidden")
end)

-- ── Helpers ─────────────────────────────────────────────────────────────
local function run(keys, cmd, desc, opts)
	opts = opts or {}
	opts.description = desc
	hl.bind(keys, hl.dsp.exec_cmd(cmd), opts)
end

local function resize(x, y)
	return hl.dsp.window.resize({ x = x, y = y, relative = true })
end

local function zoom(factor)
	return function()
		local current = math.max(hl.get_config("cursor.zoom_factor") or 1, 1)
		hl.config({ cursor = { zoom_factor = math.max(current * factor, 1) } })
	end
end

-- ── Copy/Paste  ────────────────────────────────────────────────────────
for _, key in ipairs({ "C", "V" }) do
    hl.bind("ALT + " .. key, function()
        local w = hl.get_active_window()
        if not (w and w.class == "foot") then
            hl.dispatch(hl.dsp.send_shortcut({ mods = "CTRL", key = key }))
        end
    end, { non_consuming = true, description = "Copy and paste using alt modifier (except in " .. term .. ")"})
end

-- ── Applications ────────────────────────────────────────────────────────
run("SUPER + D", ipc .. "panel-toggle launcher", "Toggle launcher")
run("SUPER + X", term, "Open terminal")
run("SUPER + Return", term, "Open terminal")
run("SUPER + W", "librewolf", "Open browser (Librewolf)")
run("SUPER + SHIFT + W", "tor-browser", "Open Tor Browser")
run("SUPER + CONTROL + W", term .. "newsboat", "Open RSS reader (newsboat)")
run("SUPER + E", filemanager, "Open file manager (yazi)")
run("SUPER + SHIFT + E", "thunar", "Open file manager (Thunar)")
run("SUPER + M", "thunderbird", "Open email client (Thunderbird)")
run("SUPER + T", editor .. "~/notes/todo.md", "Open todo list")
run("SUPER + SHIFT + T", editor .. "~/notes/all.md", "Open all notes")
run("SUPER + SHIFT + D", "rofi-rbw", "Open password manager")
run("SUPER + U", ipc .. "panel-toggle launcher /emo", "Toggle emoji launcher")
run("SUPER + O", "signal-desktop", "Open Signal")
run("SUPER + S", "handy --toggle-transcription", "Toggle Text2speech recording")

-- ── Shell / UI ──────────────────────────────────────────────────────────
run("SUPER + N", term .. "nmtui", "Open network manager TUI")
run("SUPER + SHIFT + N", "nm-connection-editor", "Open network connection editor")
run("SUPER + B", term .. "bluetui", "Open bluetooth TUI")
run("SUPER + SHIFT + B", "blueman-manager", "Open bluetooth manager")
run("SUPER + C", ipc .. "panel-toggle yuuto/calculator:panel", "Toggle calculator")
run("SUPER + comma", ipc .. "settings-toggle", "Toggle settings")
run("SUPER + A", ipc .. "panel-toggle blackbartblues/keymap:panel", "Toggle keybind cheatsheet")
run("SUPER + V", ipc .. "panel-toggle clipboard", "Toggle clipboard history")
run("SUPER + SHIFT + V", "dmenulink", "Open link picker")
run("SUPER + Backspace", ipc .. "panel-toggle session", "Toggle session menu")

-- ── Windows ─────────────────────────────────────────────────────────────
hl.bind("SUPER + Q", hl.dsp.window.close(), { description = "Close window" })
run("SUPER + SHIFT + Q", "hyprctl kill", "Force kill window")
hl.bind("SUPER + F", hl.dsp.window.fullscreen(), { description = "Toggle fullscreen" })
run("SUPER + SHIFT + F", ipc .. "bar-toggle", "Toggle bar")
hl.bind("SUPER + Space", hl.dsp.window.float(), { description = "Toggle floating" })
hl.bind("SUPER + SHIFT + Space", hl.dsp.window.pin(), { description = "Pin window" })
run("SUPER + G", "hyprfreeze -a", "Freeze window")
run("SUPER + asterisk", "hyprctl reload", "Reload Hyprland config")
run("SUPER + SHIFT + asterisk", "pkill noctalia; sleep 1; noctalia", "Restart noctalia")
hl.bind("ALT + Tab", hl.dsp.focus({ workspace = "previous" }), { description = "Previous workspace" })

-- Special workspace
hl.bind("SUPER + SHIFT + Tab", hl.dsp.window.move({ workspace = "special" }), { description = "Move window to special workspace" })
hl.bind("SUPER + Tab", hl.dsp.workspace.toggle_special(), { description = "Toggle special workspace" })

-- ── Focus / move / resize (arrows + vim keys) ───────────────────────────
local dirs = {
	{ key = "left", vim = "H", dir = "l", x = -10, y = 0 },
	{ key = "right", vim = "L", dir = "r", x = 10, y = 0 },
	{ key = "up", vim = "K", dir = "u", x = 0, y = -10 },
	{ key = "down", vim = "J", dir = "d", x = 0, y = 10 },
}

hl.bind("SUPER + R", hl.dsp.submap("resize"), { description = "Enter resize mode" })
hl.define_submap("resize", function()
	for _, d in ipairs(dirs) do
		for _, k in ipairs({ d.key, d.vim }) do
			hl.bind(k, resize(d.x, d.y), { repeating = true, description = "Resize window " .. d.key })
		end
	end
	hl.bind("catchall", hl.dsp.submap("reset"), { description = "Exit resize mode" })
end)

for _, d in ipairs(dirs) do
	for _, k in ipairs({ d.key, d.vim }) do
		hl.bind("SUPER + " .. k, hl.dsp.focus({ direction = d.dir }), { description = "Focus " .. d.key })
		hl.bind("SUPER + SHIFT + " .. k, hl.dsp.window.move({ direction = d.dir }), { description = "Move window " .. d.key })
		hl.bind("SUPER + CONTROL + " .. k, resize(d.x, d.y), { repeating = true, description = "Resize window " .. d.key })
	end
end

-- ── Workspaces ──────────────────────────────────────────────────────────
for i = 1, 10 do
	local key = "code:" .. (9 + i) -- row of digits, layout independent
	local ws = tostring(i)
	hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = ws }), { description = "Switch to workspace " .. ws })
	hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws }), { description = "Move window to workspace " .. ws })
	hl.bind("SUPER + CONTROL + " .. key, hl.dsp.window.move({ workspace = ws, follow = false }), { description = "Move window to workspace " .. ws .. " silently" })
end

hl.bind("SUPER + I", hl.dsp.workspace.swap_monitors({ monitor1 = "current", monitor2 = "+1" }), { description = "Swap workspace with next monitor" })
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "+1" }), { description = "Focus next workspace" })
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "-1" }), { description = "Focus previous workspace" })

-- ── Mouse ───────────────────────────────────────────────────────────────
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Drag window" })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- ── Zoom ────────────────────────────────────────────────────────────────
hl.bind("SUPER + Z", zoom(1.25), { description = "Zoom in" })
hl.bind("SUPER + SHIFT + Z", zoom(1 / 1.25), { description = "Zoom out" })
hl.bind("SUPER + SHIFT + mouse_down", zoom(1.25), { description = "Zoom in" })
hl.bind("SUPER + SHIFT + mouse_up", zoom(1 / 1.25), { description = "Zoom out" })

-- ── Screenshots ─────────────────────────────────────────────────────────
run("SUPER + P", ipc .. "plugin alexander/screen-toolkit:service all toggle", "Toggle screen toolkit")
run("SUPER + SHIFT + S", "screenshot region", "Screenshot region")
run("Print", "screenshot fullscreen", "Screenshot fullscreen")
run("CONTROL + Print", "screenshot display", "Screenshot display")
run("SHIFT + CONTROL + Print", "screenshot region", "Screenshot region")

-- ── Media / Fn keys ─────────────────────────────────────────────────────
run("XF86AudioRaiseVolume", ipc .. "volume-up", "Volume up", { locked = true, repeating = true })
run("XF86AudioLowerVolume", ipc .. "volume-down", "Volume down", { locked = true, repeating = true })
run("XF86AudioMute", ipc .. "volume-mute", "Mute volume", { locked = true })
run("XF86AudioMicMute", ipc .. "mic-mute", "Mute microphone", { locked = true })
run("XF86MonBrightnessUp", ipc .. "brightness-up", "Brightness up", { locked = true, repeating = true })
run("XF86MonBrightnessDown", ipc .. "brightness-down", "Brightness down", { locked = true, repeating = true })

run("SUPER + XF86AudioRaiseVolume", term .. "pulsemixer", "Open volume mixer")
run("SUPER + XF86AudioLowerVolume", term .. "pulsemixer", "Open volume mixer")

run("XF86AudioPlay",  ipc .. "media toggle", "Play/pause media")
run("XF86AudioPause", ipc .. "media pause", "Pause media")
run("XF86AudioNext", ipc .. "media next", "Next track")
run("XF86AudioPrev", ipc .. "media previous", "Previous track")

run("XF86Tools", "systemctl suspend-then-hibernate", "Suspend then hibernate")
run("code:156", "~/.local/bin/monitor_mode_switcher t", "Toggle monitor mode")

-- ── Gestures ────────────────────────────────────────────────────────────
hl.gesture({ fingers = 2, direction = "pinch", action = "cursorZoom", zoom_level = 1.2, mode = "live" })
hl.gesture({ fingers = 3, direction = "horizontal", scale = 1.5, action = "workspace" })
hl.gesture({ fingers = 3, direction = "up", scale = 1.5, action = "fullscreen" })
hl.gesture({ fingers = 4, direction = "swipe", scale = 1.5, action = "move" })

-- ── Unbound keys (available) ────────────────────────────────────────────
-- SUPER
-- hl.bind("SUPER + Y", ...)
-- SUPER SHIFT
-- hl.bind("SUPER + SHIFT + M", ...) -- elisa
-- hl.bind("SUPER + SHIFT + A", ...)
-- hl.bind("SUPER + SHIFT + C", ...)
-- hl.bind("SUPER + SHIFT + G", ...)
-- hl.bind("SUPER + SHIFT + I", ...)
-- hl.bind("SUPER + SHIFT + O", ...)
-- hl.bind("SUPER + SHIFT + P", ...)
-- hl.bind("SUPER + SHIFT + R", ...)
-- hl.bind("SUPER + SHIFT + U", ...)
-- hl.bind("SUPER + SHIFT + X", ...)
-- hl.bind("SUPER + SHIFT + Y", ...)
-- SUPER CONTROL
-- hl.bind("SUPER + CONTROL + B", ...)
-- hl.bind("SUPER + CONTROL + C", ...)
-- hl.bind("SUPER + CONTROL + D", ...)
-- hl.bind("SUPER + CONTROL + E", ...)
-- hl.bind("SUPER + CONTROL + F", ...)
-- hl.bind("SUPER + CONTROL + G", ...)
-- hl.bind("SUPER + CONTROL + I", ...)
-- hl.bind("SUPER + CONTROL + M", ...)
-- hl.bind("SUPER + CONTROL + O", ...)
-- hl.bind("SUPER + CONTROL + P", ...)
-- hl.bind("SUPER + CONTROL + Q", ...)
-- hl.bind("SUPER + CONTROL + R", ...)
-- hl.bind("SUPER + CONTROL + S", ...)
-- hl.bind("SUPER + CONTROL + T", ...)
-- hl.bind("SUPER + CONTROL + U", ...)
-- hl.bind("SUPER + CONTROL + V", ...)
-- hl.bind("SUPER + CONTROL + X", ...)
-- hl.bind("SUPER + CONTROL + Y", ...)
-- hl.bind("SUPER + CONTROL + Z", ...)
-- XF86
-- hl.bind("XF86AudioStop", ...)
-- hl.bind("XF86AudioMedia", ...)
-- hl.bind("XF86AudioRecord", ...)
-- hl.bind("XF86AudioRewind", ...)
-- hl.bind("XF86AudioForward", ...)
-- hl.bind("XF86AudioRepeat", ...)
-- hl.bind("XF86AudioRandomPlay", ...)
-- hl.bind("XF86KbdBrightnessUp", ...)
-- hl.bind("XF86KbdBrightnessDown", ...)
-- hl.bind("XF86KbdLightOnOff", ...)
-- hl.bind("XF86TouchpadToggle", ...)
-- hl.bind("XF86TouchpadOn", ...)
-- hl.bind("XF86TouchpadOff", ...)
-- hl.bind("XF86Display", ...)
-- hl.bind("XF86ScreenSaver", ...)
-- hl.bind("XF86PowerOff", ...)
-- hl.bind("XF86Sleep", ...)
-- hl.bind("XF86WakeUp", ...)
-- hl.bind("XF86Suspend", ...)
-- hl.bind("XF86Hibernate", ...)
-- hl.bind("XF86WebCam", ...)
-- hl.bind("XF86Camera", ...)
-- hl.bind("XF86Launch0", ...)
-- hl.bind("XF86Launch1", ...)
-- hl.bind("XF86Launch2", ...)
-- hl.bind("XF86Launch3", ...)
-- hl.bind("XF86Launch4", ...)
-- hl.bind("XF86Launch5", ...)
-- hl.bind("XF86Launch6", ...)
-- hl.bind("XF86Launch7", ...)
-- hl.bind("XF86Launch8", ...)
-- hl.bind("XF86Launch9", ...)
-- hl.bind("XF86Explorer", ...)
-- hl.bind("XF86Search", ...)
-- hl.bind("XF86HomePage", ...)
-- hl.bind("XF86Mail", ...)
-- hl.bind("XF86Messenger", ...)
-- hl.bind("XF86Calculator", ...)
-- hl.bind("XF86Calendar", ...)
-- hl.bind("XF86Documents", ...)
-- hl.bind("XF86Favorites", ...)
-- hl.bind("XF86MyComputer", ...)
-- hl.bind("XF86Shop", ...)
-- hl.bind("XF86Bluetooth", ...)
-- hl.bind("XF86WLAN", ...)
-- hl.bind("XF86RFKill", ...)
-- hl.bind("XF86Eject", ...)
-- hl.bind("Menu", ...)

-- Noctalia color templates
require("noctalia").apply_theme()
