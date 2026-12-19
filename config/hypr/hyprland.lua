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
