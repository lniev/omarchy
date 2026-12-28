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
if cupertino_theme_active() then
  o.window(
    "(Alacritty|kitty|com\\.mitchellh\\.ghostty|foot|org\\.codeberg\\.dnkl\\.foot|wezterm|org\\.omarchy\\.btop|org\\.omarchy\\.terminal|org\\.omarchy\\.bash|TUI\\..*)",
    { opacity = "0.82 override 0.82 override 1.0 override" }
  )
  local glass_apps = {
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
  for _, class in ipairs(glass_apps) do
    o.window(class, { opacity = "0.82 override 0.82 override 1.0 override", tag = "+cupertino-glass" })
  end
  o.window({ tag = "cupertino-glass" }, { opacity = "0.82 override 0.82 override 1.0 override" })

  -- Re-evaluate the rules on already-open windows after a config reload; the
  -- Lua rule handles call ruleEngine()->updateAllRules() through set_enabled.
  local reapply = hl.window_rule({
    name = "cupertino-glass-reapply",
    match = { class = "^cupertino-glass-reapply$" },
    opacity = "1.0",
  })
  reapply:set_enabled(true)
  hl.on("config.reloaded", function()
    hl.timer(function()
      if reapply then reapply:set_enabled(true) end
    end, { type = "oneshot", timeout = 300 })
  end)
end
