local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- No Windows, abre direto no WSL Ubuntu; em Linux nativo (Fedora) usa o shell local (zsh)
if wezterm.target_triple:find('windows') then
  config.default_domain = 'WSL:Ubuntu'
end

-- Fonte (a mesma do zsh / Powerlevel10k)
config.font = wezterm.font 'MesloLGS NF'
config.font_size = 13.0

-- Tema escuro (fundo preto) como padrão + esquema claro para alternar
config.color_schemes = {
  ['Preto'] = {
    foreground = '#c0c0c0',
    background = '#000000',
    cursor_bg = '#c0c0c0',
    cursor_fg = '#000000',
    cursor_border = '#c0c0c0',
    selection_fg = '#000000',
    selection_bg = '#5a5a5a',
    ansi = { '#000000', '#cc0000', '#4e9a06', '#c4a000', '#3465a4', '#75507b', '#06989a', '#d3d7cf' },
    brights = { '#555753', '#ef2929', '#8ae234', '#fce94f', '#729fcf', '#ad7fa8', '#34e2e2', '#eeeeec' },
  },
}
config.color_scheme = 'Preto'

-- Guias na barra de título (estilo Windows Terminal): botões integrados
config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
config.integrated_title_button_style = 'Windows'
config.integrated_title_button_alignment = 'Right'
config.use_fancy_tab_bar = true
config.tab_bar_at_bottom = false
config.show_new_tab_button_in_tab_bar = true

-- Altura da barra de guias: quanto maior o font_size, mais alta a guia
config.window_frame = {
  font = wezterm.font { family = 'MesloLGS NF', weight = 'Bold' },
  font_size = 12.0,
}

-- Histórico maior (útil pra ver logs longos do Docker)
config.scrollback_lines = 10000

-- Alternar tema claro/escuro manualmente com Ctrl+Shift+L
wezterm.on('toggle-theme', function(window, pane)
  local overrides = window:get_config_overrides() or {}
  if overrides.color_scheme == 'Builtin Solarized Light' then
    overrides.color_scheme = 'Preto'
  else
    overrides.color_scheme = 'Builtin Solarized Light'
  end
  window:set_config_overrides(overrides)
end)

config.keys = {
  { key = 'L', mods = 'CTRL|SHIFT', action = wezterm.action.EmitEvent 'toggle-theme' },
}

return config
