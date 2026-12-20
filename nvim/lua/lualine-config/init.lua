-- local htheme = require'lualine-config.theme'

-- require('lualine').setup {
--   options = {
--     theme = htheme,
--     component_separators = '|',
--     section_separators = { left = '', right = '' },
--   },
--   sections = {
--     lualine_a = {
--       { 'mode', separator = { left = '' }, right_padding = 2 },
--     },
--     lualine_b = { 'filename', 'branch' },
--     lualine_c = { 'fileformat' },
--     lualine_x = {},
--     lualine_y = { 'filetype', 'progress' },
--     lualine_z = {
--       { 'location', separator = { right = '' }, left_padding = 2 },
--     },
--   },
--   inactive_sections = {
--     lualine_a = {},
--     lualine_b = {},
--     lualine_c = {},
--     lualine_x = {},
--     lualine_y = {},
--     lualine_z = { 'location' },
--   },
--   tabline = {},
--   extensions = {},
-- }





-- Nuevas configuraciones
-- Eviline config for lualine
-- Author: shadmansaleh
-- Credit: glepnir
-- Configuración para lualine
local lualine = require('lualine')

-- Tabla de colores para la barra de estado
local colors = {
  bg       = 'guibg', -- '#FFFFFF',  Color de fondo blanco
  fg       = 'guifg', --'#000000',  Color de texto negro
  yellow   = '#ECBE7B',
  cyan     = '#008080',
  darkblue = '#081633',
  green    = '#98be65',
  orange   = '#FF8800',
  violet   = '#a9a1e1',
  magenta  = '#c678dd',
  blue     = '#51afef',
  red      = '#ec5f67',
  black    = '#000000', -- Color negro para las letras
  white    = '#FFFFFF', -- Color blanco
}

-- Tabla de colores para los diferentes modos de Neovim
local mode_color = {
  n = colors.green,     -- Normal mode (fondo verde)
  i = colors.yellow,    -- Insert mode
  v = colors.blue,      -- Visual mode
  [''] = colors.blue, -- Visual block mode
  V = colors.blue,      -- Visual line mode
  c = colors.magenta,   -- Command mode
  no = colors.red,      -- Operator-pending mode
  s = colors.orange,    -- Select mode
  S = colors.orange,    -- Select line mode
  [''] = colors.orange, -- Select block mode
  ic = colors.cyan,     -- Insert mode completion
  R = colors.violet,    -- Replace mode
  Rv = colors.violet,   -- Replace mode (visual)
  cv = colors.red,      -- Command-line mode
  ce = colors.red,      -- Command-line mode
  r = colors.cyan,      -- Hit-enter mode
  rm = colors.cyan,     -- Hit-enter mode
  ['r?'] = colors.cyan, -- Hit-enter mode
  ['!'] = colors.red,   -- Shell mode
  t = colors.orange,    -- Terminal mode
}

-- Condiciones para mostrar componentes
local conditions = {
  buffer_not_empty = function()
    return vim.fn.empty(vim.fn.expand('%:t')) ~= 1
  end,
  hide_in_width = function()
    return vim.fn.winwidth(0) > 80
  end,
  check_git_workspace = function()
    local filepath = vim.fn.expand('%:p:h')
    local gitdir = vim.fn.finddir('.git', filepath .. ';')
    return gitdir and #gitdir > 0 and #gitdir < #filepath
  end,
}

-- Configuración para lualine
local config = {
  options = {
    component_separators = '',
    section_separators = '',
    theme = {
      -- b (archivo + modo) con los mismos colores que c
      normal = { b = { fg = colors.fg, bg = colors.bg }, c = { fg = colors.fg, bg = colors.bg } },
      inactive = { b = { fg = colors.fg, bg = colors.bg }, c = { fg = colors.fg, bg = colors.bg } },
    },
  },
  sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_y = {},
    lualine_z = {},
    lualine_c = {},
    lualine_x = {},
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_y = {},
    lualine_z = {},
    lualine_c = {},
    lualine_x = {},
  },
}

-- Inserta un componente fijo a la izquierda (lualine_b). lualine pone el
-- punto de recorte (%<) al inicio de lualine_c: en ventanas estrechas se
-- recorta lo que va después (VimTeX, LSP…) y archivo + modo siempre se ven.
local function ins_fixed(component)
  table.insert(config.sections.lualine_b, component)
end

-- Inserta un componente en la sección izquierda de lualine_c
local function ins_left(component)
  table.insert(config.sections.lualine_c, component)
end

-- Inserta un componente en la sección derecha de lualine_x
local function ins_right(component)
  table.insert(config.sections.lualine_x, component)
end

local lalex = require('lalex.tex')

-- ============================================================
-- LALEX v2 · Statusline técnica
--   izquierda: archivo · modo (bloque de color, en español) · estado VimTeX · diagnósticos
--   centro:    servidor LSP
--   derecha:   ortografía (ES) · conceal · rama Git · diff · posición
-- ============================================================

-- Archivo actual (ruta relativa)
ins_fixed {
  'filename',
  file_status = true,
  newfile_status = true,
  path = 1,
  shorting_target = 40,
  symbols = {
    modified = '  ',
    readonly = '  ',
    unnamed = 'Sin nombre',
  },
  color = { fg = colors.fg, bg = colors.bg, gui = 'bold' },
  padding = { left = 1, right = 1 },
}

-- Bloque del modo, justo después del archivo: barra de color + nombre
ins_fixed {
  function()
    return '▊'
  end,
  color = function()
    return { fg = mode_color[vim.fn.mode()] }
  end,
  padding = { left = 0, right = 1 },
}

-- Nombre del modo actual (español) con letra negra sobre el color del modo
ins_fixed {
  function()
    local mode_text = {
      n = 'NORMAL',
      i = 'INSERTA',
      v = 'VISUAL',
      ['\22'] = 'V-BLOQUE',
      V = 'V-LÍNEA',
      c = 'COMANDO',
      s = 'SELECCIÓN',
      S = 'SELECCIÓN',
      ['\19'] = 'SELECCIÓN',
      ic = 'INSERTA',
      R = 'REEMPLAZAR',
      Rv = 'REEMPLAZAR',
      cv = 'COMANDO',
      ce = 'COMANDO',
      r = 'ENTER',
      rm = 'MÁS',
      ['r?'] = 'CONFIRMAR',
      ['!'] = 'SHELL',
      t = 'TERMINAL',
    }
    local mode = vim.fn.mode()
    return mode_text[mode] or mode
  end,
  color = function()
    return { fg = colors.black, bg = mode_color[vim.fn.mode()], gui = 'bold' }
  end,
  padding = { left = 1, right = 1 },
}

-- Estado de compilación VimTeX (○ inactivo · ◐ compilando · ● OK · ✗ error)
ins_left {
  lalex.vimtex_status,
  cond = function() return vim.b.vimtex ~= nil end,
  color = lalex.vimtex_status_color,
}

-- Diagnósticos de LSP
ins_left {
  'diagnostics',
  sources = { 'nvim_diagnostic' },
  symbols = { error = ' ', warn = ' ', info = ' ' },
  diagnostics_color = {
    error = { fg = colors.red },
    warn = { fg = colors.yellow },
    info = { fg = colors.cyan },
  },
}

-- Separador central
ins_left {
  function()
    return '%='
  end,
}

-- Servidor LSP activo en el buffer
ins_left {
  function()
    local clients = vim.lsp.get_clients({ bufnr = 0 })
    if #clients == 0 then
      return ''
    end
    local names = {}
    for _, client in ipairs(clients) do
      table.insert(names, client.name)
    end
    return table.concat(names, ',')
  end,
  icon = ' ',
  color = { fg = colors.fg },
  cond = conditions.hide_in_width,
}

-- Ortografía activa (ES)
ins_right {
  lalex.spell_status,
  color = { fg = colors.cyan, gui = 'bold' },
}

-- Conceal activo en LaTeX
ins_right {
  lalex.conceal_status,
  color = { fg = colors.violet },
}

-- Rama de Git
ins_right {
  'branch',
  icon = '',
  color = { fg = colors.violet, gui = 'bold' },
}

-- Diferencias del archivo
ins_right {
  'diff',
  symbols = { added = ' ', modified = '󰝤 ', removed = ' ' },
  diff_color = {
    added = { fg = colors.green },
    modified = { fg = colors.orange },
    removed = { fg = colors.red },
  },
  cond = conditions.hide_in_width,
}

-- Posición del cursor y progreso
ins_right {
  'location',
  color = { fg = colors.magenta, gui = 'bold' },
}

ins_right {
  'progress',
  color = { fg = colors.fg },
}

-- Codificación y formato (solo en ventanas anchas)
ins_right {
  'o:encoding',
  fmt = string.upper,
  cond = conditions.hide_in_width,
  color = { fg = colors.fg },
}

ins_right {
  'fileformat',
  icons_enabled = true,
  cond = conditions.hide_in_width,
  color = { fg = colors.fg },
}

-- Refresco más ágil del estado de compilación
config.options.refresh = { statusline = 500 }
vim.api.nvim_create_autocmd('User', {
  group = vim.api.nvim_create_augroup('LalexStatusVimtex', { clear = true }),
  pattern = { 'VimtexEventCompileStarted', 'VimtexEventCompileSuccess', 'VimtexEventCompileFailed', 'VimtexEventCompileStopped' },
  callback = function()
    pcall(lualine.refresh, { place = { 'statusline' } })
  end,
})

-- Configura lualine con la configuración actual
lualine.setup(config)
