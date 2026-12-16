local wezterm = require("wezterm")

local config = wezterm.config_builder()

-- Font
config.font = wezterm.font_with_fallback({"JetBrainsMono Nerd Font", "Noto Color Emoji",})
config.hide_mouse_cursor_when_typing = true
config.hyperlink_rules = wezterm.default_hyperlink_rules()
config.font_size = 12.5
config.line_height = 1.1
config.default_prog = { "/usr/bin/zsh", "-l" }
-- Colors come from the static scheme in colors/Dark.toml
-- (set via config.color_scheme below) so the terminal follows theme changes.

-- Window
config.window_decorations = "NONE"
-- Tab bar only appears once a second tab is opened (Ctrl+Shift+T)
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.tab_max_width = 32
-- Tiling WM: changing font size must not try to resize the window
config.adjust_window_size_when_changing_font_size = false
-- Dim unfocused panes so the active split is obvious
config.inactive_pane_hsb = { saturation = 0.9, brightness = 0.6 }
config.window_close_confirmation = "NeverPrompt"
config.window_padding = {
	left = 8,
	right = 8,
	top = 8,
	bottom = 8,
}

config.initial_cols = 120
config.initial_rows = 32

-- Opacity & Blur (Hyprland)
config.window_background_opacity = 0.85
config.text_background_opacity = 1.0

-- Cursor
config.default_cursor_style = "BlinkingBar"
config.cursor_blink_rate = 600

-- Performance
config.max_fps = 144
config.animation_fps = 144
config.front_end = "WebGpu"

-- On battery, blink the cursor on and off instead of fading it at
-- animation_fps: the fade redraws the window up to 144 times a second and
-- keeps the GPU from sleeping. Checked on every status update (about 1 s).
wezterm.on("update-status", function(window)
	local on_battery = false
	for _, b in ipairs(wezterm.battery_info()) do
		if b.state == "Discharging" then
			on_battery = true
		end
	end
	local overrides = window:get_config_overrides() or {}
	local want = on_battery and 1 or nil
	if overrides.animation_fps ~= want then
		overrides.animation_fps = want
		window:set_config_overrides(overrides)
	end
end)

-- Scrollback
config.scrollback_lines = 100000

-- Disable audible bell
config.audible_bell = "Disabled"

-- Keybindings
config.keys = {
	{
		key = "Enter",
		mods = "ALT",
		action = wezterm.action.ToggleFullScreen,
	},
	{
		key = "c",
		mods = "CTRL|SHIFT",
		action = wezterm.action.CopyTo("Clipboard"),
	},
	{
		key = "v",
		mods = "CTRL|SHIFT",
		action = wezterm.action.PasteFrom("Clipboard"),
	},
	{
		key = "t",
		mods = "CTRL|SHIFT",
		action = wezterm.action.SpawnTab("CurrentPaneDomain"),
	},
	{
		key = "w",
		mods = "CTRL|SHIFT",
		action = wezterm.action.CloseCurrentPane({ confirm = false }), -- closes the tab when it is the last pane
	},
	-- Panes: split right / split down. Defaults still apply: Ctrl+Shift+Arrows
	-- to move between panes, Ctrl+Shift+Z to zoom, Ctrl+Shift+X copy mode.
	{
		key = "d",
		mods = "CTRL|SHIFT",
		action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "e",
		mods = "CTRL|SHIFT",
		action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
	},
}

config.color_scheme = "Karan Dark"

-- glyph writes its palette here; it overrides the scheme and wezterm reloads on change
local palette = os.getenv("HOME") .. "/.config/demonshot/wezterm.lua"
wezterm.add_to_config_reload_watch_list(palette)
local ok, colors = pcall(dofile, palette)
if ok and type(colors) == "table" then
	config.colors = colors
end

return config
