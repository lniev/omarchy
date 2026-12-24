-- Cupertino Glass: macOS-like motion, soft shadows and frosted glass.

-- Curves tuned to macOS: a quick take-off with a long, soft settle.
hl.curve("cupertinoOut", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("cupertinoIn", { type = "bezier", points = { { 0.4, 0 }, { 1, 1 } } })
hl.curve("cupertinoInOut", { type = "bezier", points = { { 0.42, 0 }, { 0.58, 1 } } })

-- Windows scale in from just under full size like macOS sheets and panels,
-- and leave a little faster, instead of the larger default pop.
hl.animation({ leaf = "windows", enabled = true, speed = 2.8, bezier = "cupertinoOut" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.4, bezier = "cupertinoOut", style = "popin 94%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.6, bezier = "cupertinoIn", style = "popin 96%" })
hl.animation({ leaf = "border", enabled = true, speed = 2.6, bezier = "cupertinoOut" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.2, bezier = "cupertinoOut" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.0, bezier = "cupertinoIn" })

-- Shell layers, notifications and panels fade and settle on the same rhythm.
hl.animation({ leaf = "layers", enabled = true, speed = 2.4, bezier = "cupertinoOut" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.4, bezier = "cupertinoOut", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.2, bezier = "cupertinoIn", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.3, bezier = "cupertinoOut" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.0, bezier = "cupertinoIn" })

-- No focused-window accent border in this theme.
local active_border_color = "rgba(00000000)"
local inactive_border_color = "rgba(00000000)"

hl.config({
  general = {
    border_size = 0,
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },

  decoration = {
    -- Squircle corners; the shell mirrors this as Style.cornerRadius for its
    -- menus, popups, panels and launcher.
    rounding = 14,
    rounding_power = 4,

    -- A deeper, wider macOS-like ambient shadow under every window.
    shadow = {
      enabled = true,
      range = 30,
      render_power = 4,
      color = "rgba(00000073)",
      color_inactive = "rgba(0000003d)",
      offset = { 0, 8 },
      scale = 1.0,
    },

    -- Thick, soft frosted glass for every see-through surface of this theme.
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

-- Cupertino Glass: keep browsers, web apps and ordinary app windows opaque,
-- while terminals and selected apps stay see-through and frosted.
o.window(".*", { opacity = "1.0 override 1.0 override 1.0 override" })
-- Only actual terminal windows stay see-through and frosted. (The default
-- terminal tag also covers every org.omarchy.* app, so match them by class.)
o.window(
  "(Alacritty|kitty|com\\.mitchellh\\.ghostty|foot|org\\.codeberg\\.dnkl\\.foot|wezterm|org\\.omarchy\\.btop|org\\.omarchy\\.terminal|org\\.omarchy\\.bash|TUI\\..*)",
  { opacity = "0.82 override 0.82 override 1.0 override" }
)
-- Apps that also get the frosted glass window: OpenCode agent, Files (Folio),
-- Orca IDE, Zed, Clash Verge and a few others. Fullscreen stays opaque. The
-- tag rule at the end lets an already-open window (for example one opened at
-- login) pick up the glass opacity when it is tagged later.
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

-- Re-apply the glass tag after startup and after any config reload, so windows
-- that were already open before the rules loaded (for example session-restored
-- apps at login) still receive the glass opacity.
local function apply_glass_tags()
  for _, window in ipairs(hl.get_windows()) do
    local class = window.class or ""
    for _, pattern in ipairs(glass_apps) do
      if class:match(pattern) then
        hl.dispatch(hl.dsp.window.tag({ tag = "+cupertino-glass", window = window }))
        break
      end
    end
  end
end

hl.on("hyprland.start", function()
  hl.timer(apply_glass_tags, { type = "oneshot", timeout = 1200 })
  hl.timer(apply_glass_tags, { type = "oneshot", timeout = 5000 })
end)
hl.on("config.reloaded", function()
  hl.timer(apply_glass_tags, { type = "oneshot", timeout = 500 })
end)

-- Cupertino Glass: blur the shell's own layers (bar, dock, menus,
-- notifications, OSD, polkit, panels and pickers) while this theme is active.
hl.layer_rule({
  match = {
    namespace = "^(omarchy-bar|omarchy-dock|omarchy-menu|omarchy-notifications|omarchy-osd|omarchy-polkit|omarchy-reminders|omarchy-clipboard|omarchy-emojis|omarchy-image-selector|omarchy-keyboard-panel|omarchy-network-qr)$",
  },
  blur = true,
  ignore_alpha = 0.3,
})

-- Blur popups attached to the bar (tray drawer/menu, tooltips and other
-- PopupCard panels) as well, not just the bar itself. Hyprland only blurs
-- layer-shell popups when the parent layer rule sets blur_popups.
hl.layer_rule({
  match = { namespace = "^omarchy-bar$" },
  blur_popups = true,
})
