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
      normal = { c = { fg = colors.fg, bg = colors.bg } }, -- Fondo verde, letra negra
      inactive = { c = { fg = colors.fg, bg = colors.bg } },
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

-- Inserta un componente en la sección izquierda de lualine_c
local function ins_left(component)
  table.insert(config.sections.lualine_c, component)
end

-- Inserta un componente en la sección derecha de lualine_x
local function ins_right(component)
  table.insert(config.sections.lualine_x, component)
end

-- Inserta un componente para mostrar el símbolo y color del modo actual
ins_left {
  function()
    return '▊'
  end,
  color = function()
    return { fg = mode_color[vim.fn.mode()]} 
  end,
  padding = { left = 0, right = 1 },
}

-- Inserta un componente para mostrar el nombre del archivo actual
ins_left {
  'filename',
  file_status = true,
  newfile_status = true,
  path = 1,
  shorting_target = 40,
  symbols = {
    modified = '  ',
    readonly = '  ',
    unnamed = 'Unnamed',
  },
  color = { fg = colors.fg, bg = colors.bg },
  padding = { left = 1, right = 1 },
}

-- Inserta un componente para mostrar el nombre del modo actual con letra negra
ins_left {
  function()
    local mode = vim.fn.mode()
    local mode_text = {
      n = 'NORMAL',
      i = 'INSERT',
      v = 'VISUAL',
      [''] = 'VISUAL',
      V = 'VISUAL',
      c = 'COMMAND',
      s = 'SELECT',
      S = 'SELECT',
      [''] = 'SELECT',
      ic = 'INSERT',
      R = 'REPLACE',
      Rv = 'REPLACE',
      cv = 'COMMAND',
      ce = 'COMMAND',
      r = 'HIT-ENTER',
      rm = 'HIT-ENTER',
      ['r?'] = 'HIT-ENTER',
      ['!'] = 'SHELL',
      t = 'TERMINAL',
    }
    return mode_text[mode] or mode
  end,
  color = function()
    return { fg = colors.black, bg = mode_color[vim.fn.mode()] }
  end,
  padding = { left = 1, right = 1 },
}

-- Inserta un componente para mostrar el tamaño del archivo si el buffer no está vacío
ins_left {
  'filesize',
  cond = conditions.buffer_not_empty,
  color = { fg = colors.yellow }, -- Cambia el color del tamaño del archivo a blanco
}

-- Inserta un componente para mostrar la ubicación del cursor
ins_left {
  'location',
  color = { fg = colors.magenta, gui = 'bold' },
}

-- Inserta un componente para mostrar el progreso del archivo
ins_left {
  'progress',
  color = { fg = colors.fg, gui = 'bold' },
}

-- Inserta un componente para mostrar los diagnósticos de LSP
ins_left {
  'diagnostics',
  sources = { 'nvim_diagnostic' },
  symbols = { error = ' ', warn = ' ', info = ' ' },
  diagnostics_color = {
    color_error = { fg = colors.red },
    color_warn = { fg = colors.yellow },
    color_info = { fg = colors.cyan },
  },
}

-- Inserta un separador central
ins_left {
  function()
    return '%='
  end,
}

-- Inserta un componente para mostrar el nombre del servidor LSP activo
ins_left {
  function()
    local msg = '󱃞 '
    local buf_ft = vim.api.nvim_buf_get_option(0, 'filetype')
    local clients = vim.lsp.get_active_clients()
    if next(clients) == nil then
      return msg
    end
    for _, client in ipairs(clients) do
      local filetypes = client.config.filetypes
      if filetypes and vim.fn.index(filetypes, buf_ft) ~= -1 then
        return client.name
      end
    end
    return msg
  end,
  icon = ' :',
  color = { fg = colors.fg, gui = 'bold' },
}

-- Inserta un componente para mostrar la codificación del archivo si la ventana es lo suficientemente ancha
ins_right {
  'o:encoding',
  fmt = string.upper,
  cond = conditions.hide_in_width,
  color = function()
    return {
      fg = mode_color[vim.fn.mode()],  -- Cambia el color del primer plano según el modo
      bg = nil,  -- No aplica color de fondo
      gui = 'bold'
    }
  end,
}

-- Inserta un componente para mostrar el formato del archivo
ins_right {
  'fileformat',
  fmt = string.upper,
  icons_enabled = true,
  color = function()
    return {
      fg = mode_color[vim.fn.mode()],  -- Cambia el color del texto según el modo
      bg = nil,  -- No aplica color de fondo
      gui = 'bold'
    }
  end,
}

-- Inserta un componente para mostrar la rama de Git
ins_right {
  'branch',
  icon = '',
  color = { fg = colors.violet, gui = 'bold' },
}

-- Inserta un componente para mostrar las diferencias en el archivo si la ventana es lo suficientemente ancha
ins_right {
  'diff',
  symbols = { added = ' ', modified = '󰝤 ', removed = ' ' },
  diff_color = {
    added = { fg = colors.green },
    modified = { fg = colors.orange },
    removed = { fg = colors.red },
  },
  cond = conditions.hide_in_width,
}

-- Configura lualine con la configuración actual
lualine.setup(config)
