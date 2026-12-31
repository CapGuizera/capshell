-- capshell: replaces HyDE's Waybar with the capshell bar (Quickshell).
-- Loaded by ~/.config/hypr/hyprland.lua with:  pcall(require, "capshell")
-- To turn it off: delete that line (or run "capshell use-waybar").

local bin = os.getenv("HOME") .. "/.local/bin/capshell"

-- At login HyDE runs hyde.config.start.bar; instead of Waybar it starts the chosen
-- bar (capshell by default, or Waybar if you ran "capshell use-waybar").
if hyde and hyde.config and hyde.config.start then
	hyde.config.start.bar = bin .. " autostart"
end

local ns = "^(capshell-bar|capshell-popup)$"

-- blur behind the pills and panels (only where there are visible pixels)
hl.layer_rule({
	name = "capshell_blur",
	match = { namespace = ns },
	blur = true,
})
hl.layer_rule({
	name = "capshell_ignore_alpha",
	match = { namespace = ns },
	ignore_alpha = 0,
})
-- the panels animate themselves; without this Hyprland would animate the whole layer
hl.layer_rule({
	name = "capshell_popup_no_anim",
	match = { namespace = "^(capshell-popup)$" },
	no_anim = true,
})

-- the avatar file chooser opens floating and centered
hl.window_rule({
	name = "capshell_avatar_picker",
	match = { title = "^(capshell: choose avatar)$" },
	float = true,
	center = true,
	size = "960 640",
})

-- messengers come to the front when opened again (tray icon, app launcher, notification),
-- even if they are on another workspace (Hyprland ignores these requests by default)
hl.window_rule({
	name = "capshell_messengers_activate",
	match = { class = "^(discord|vesktop|WebCord|org.telegram.desktop|telegram-desktop)$" },
	focus_on_activate = true,
})

-- terminal background (bar colors > Terminal): opaque when it is "Dark", or "Automatic"
-- with a black/tinted bar, so that color is not mixed with the wallpaper behind it
do
	local f = io.open(os.getenv("HOME") .. "/.config/capshell/colors.json")
	local txt = f and f:read("*a") or ""
	if f then f:close() end
	local dark = txt:match('"terminal"%s*:%s*"dark"')
	local solidBar = txt:match('"background"%s*:%s*"black"') or txt:match('"background"%s*:%s*"tinted"')
	if dark or solidBar then
		hl.window_rule({
			name = "capshell_terminal_opaque",
			match = { class = "^(kitty)$" },
			opacity = "1.0 override 1.0 override",
		})
	end
end
