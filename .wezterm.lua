local wezterm = require 'wezterm'
return {
  front_end = "WebGpu", -- if you see glitches, change to "OpenGL"
  webgpu_power_preference = "HighPerformance",
  use_fancy_tab_bar = false,
  hide_tab_bar_if_only_one_tab = true,
  animation_fps = 1,
  max_fps = 120,
  window_background_opacity = 0.75,
  macos_window_background_blur = 20, -- macOS only
}
