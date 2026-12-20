-- ============================================================
-- LALEX · ftplugin/tex.lua
-- Configuración global para LaTeX que solo debe ejecutarse UNA vez por
-- sesión (antes se repetía en cada buffer .tex: reglas duplicadas de
-- autopairs y un ibl.setup() completo por buffer).
-- Las opciones locales y atajos por buffer están en after/ftplugin/tex.lua.
-- ============================================================

if vim.g.lalex_tex_global_loaded then
  return
end
vim.g.lalex_tex_global_loaded = true

-- Autopairs
local ok_np, npairs = pcall(require, 'nvim-autopairs')
if ok_np then
  local Rule = require('nvim-autopairs.rule')
  -- npairs.add_rule(Rule("$","$","tex"))
  npairs.add_rule(Rule('`', '', 'tex'))
  npairs.add_rule(Rule("'", '', 'tex'))
end

-- blankline config
local highlight = {
  'TSRainbowGreen',
  'TSRainbowYellow',
  'TSRainbowOrange',
  'TSRainbowRed',
  'TSRainbowViolet',
  'TSRainbowCyan',
  'TSRainbowBlue',
}

local ok_ibl, ibl = pcall(require, 'ibl')
if not ok_ibl then
  return
end

local hooks = require('ibl.hooks')
-- Los grupos TSRainbow* los definía nvim-ts-rainbow2 (ya retirado): se
-- crean aquí como respaldo para que ibl no falle. `default = true` respeta
-- cualquier definición previa del esquema de colores.
hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
  local set = vim.api.nvim_set_hl
  set(0, 'RainbowRed', { fg = '#E06C75' })
  set(0, 'RainbowYellow', { fg = '#E5C07B' })
  set(0, 'RainbowBlue', { fg = '#61AFEF' })
  set(0, 'RainbowOrange', { fg = '#D19A66' })
  set(0, 'RainbowGreen', { fg = '#98C379' })
  set(0, 'RainbowViolet', { fg = '#C678DD' })
  set(0, 'RainbowCyan', { fg = '#56B6C2' })
  set(0, 'TSRainbowRed', { fg = '#E06C75', default = true })
  set(0, 'TSRainbowYellow', { fg = '#E5C07B', default = true })
  set(0, 'TSRainbowBlue', { fg = '#61AFEF', default = true })
  set(0, 'TSRainbowOrange', { fg = '#D19A66', default = true })
  set(0, 'TSRainbowGreen', { fg = '#98C379', default = true })
  set(0, 'TSRainbowViolet', { fg = '#C678DD', default = true })
  set(0, 'TSRainbowCyan', { fg = '#56B6C2', default = true })
end)

ibl.setup({ indent = { highlight = highlight } })
