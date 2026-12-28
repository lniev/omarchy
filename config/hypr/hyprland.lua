-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false
--
-- Disable Omarchy's default touchpad gestures. Add your own in hypr/input.lua.
-- omarchy_default_gestures = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Cupertino Glass only: re-apply this theme's deeper frosted blur after the
-- toggles, since the Glassy dock toggle loads its lighter blur preset after
-- the theme file. Other themes keep their own/stock blur settings.
local function cupertino_theme_active()
  local state = os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")
  local file = io.open(state .. "/omarchy/current/theme.name", "r")
  if not file then return false end
  local name = file:read("*l")
  file:close()
  return name == "cupertino-glass"
end

local function omarchy_toggle_exists(name)
  local state = os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")
  local file = io.open(state .. "/omarchy/toggles/hypr/" .. name .. ".lua", "r")
  if not file then return false end
  file:close()
  return true
end

if cupertino_theme_active() and not o.software_rendering_defaults() and not omarchy_toggle_exists("no-animations") then
  hl.config({
    decoration = {
      blur = {
        enabled = true,
        size = 8,
        passes = 3,
        new_optimizations = true,
        xray = false,
        contrast = 0.95,
        brightness = 0.82,
        noise = 0.010,
        vibrancy = 0.38,
        vibrancy_darkness = 0.38,
        popups = true,
      },
    },
  })
end

-- Cupertino Glass only: keep the window opacity rules effective after reloads
-- (toggles and workspace modes load after the theme file).
local cupertino_terminal_pattern =
  "(Alacritty|kitty|com\\.mitchellh\\.ghostty|foot|org\\.codeberg\\.dnkl\\.foot|wezterm|org\\.omarchy\\.btop|org\\.omarchy\\.terminal|org\\.omarchy\\.bash|TUI\\..*)"
local cupertino_glass_apps = {
  "^org\\.omarchy\\.agent$",
  "^folio$",
  "^orca-ide$",
  "^dev\\.zed\\.Zed$",
  "^cc-switch$",
  "^dockman$",
  "^plain$",
  "^clash-verge$",
  "^clash-verge-rev$",
  "^io\\.github\\.clash-verge-rev\\.clash-verge-rev$",
  "^kimi-code$",
}

if cupertino_theme_active() then
  o.window(cupertino_terminal_pattern, { opacity = "0.82 override 0.82 override 1.0 override" })
  for _, class in ipairs(cupertino_glass_apps) do
    o.window(class, { opacity = "0.82 override 0.82 override 1.0 override", tag = "+cupertino-glass" })
  end
  o.window({ tag = "cupertino-glass" }, { opacity = "0.82 override 0.82 override 1.0 override" })
end

local function set_window_opacity(window, active, inactive, fullscreen)
  for _, prop in ipairs({
    { name = "opacity_override", value = "1" },
    { name = "opacity", value = active },
    { name = "opacity_inactive_override", value = "1" },
    { name = "opacity_inactive", value = inactive },
    { name = "opacity_fullscreen_override", value = "1" },
    { name = "opacity_fullscreen", value = fullscreen },
  }) do
    hl.dispatch(hl.dsp.window.set_prop({ prop = prop.name, value = prop.value, window = window }))
  end
end

local function apply_cupertino_glass_opacity()
  local active = cupertino_theme_active()
  for _, window in ipairs(hl.get_windows()) do
    local class = window.class or ""
    local glass = class:match(cupertino_terminal_pattern) ~= nil
    if not glass then
      for _, pattern in ipairs(cupertino_glass_apps) do
        if class:match(pattern) then
          glass = true
          break
        end
      end
    end
    if glass then
      if active then
        set_window_opacity(window, "0.82", "0.82", "1.0")
      else
        set_window_opacity(window, "1.0", "1.0", "1.0")
      end
    end
  end
end

apply_cupertino_glass_opacity()
hl.on("hyprland.start", function()
  hl.timer(apply_cupertino_glass_opacity, { type = "oneshot", timeout = 1200 })
  hl.timer(apply_cupertino_glass_opacity, { type = "oneshot", timeout = 5000 })
end)
hl.on("config.reloaded", function()
  hl.timer(apply_cupertino_glass_opacity, { type = "oneshot", timeout = 300 })
end)
