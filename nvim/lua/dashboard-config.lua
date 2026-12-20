-- ============================================================
--
--    ██╗       █████╗  ██╗      ███████╗ ██╗  ██╗
--    ██║      ██╔══██╗ ██║      ██╔════╝ ╚██╗██╔╝
--    ██║      ███████║ ██║      █████╗    ╚███╔╝
--    ██║      ██╔══██║ ██║      ██╔══╝    ██╔██╗
--    ███████╗ ██║  ██║ ███████╗ ███████╗ ██╔╝ ██╗
--    ╚══════╝ ╚═╝  ╚═╝ ╚══════╝ ╚══════╝ ╚═╝  ╚═╝
--
--              LINEAR ALGEBRA EXECUTION
--    ────────────────────────────────────────────
--            Structural Analysis & Design
--
--    Developed by B. L. Jaramillo M.
--
-- ============================================================

local db = require('dashboard')
local icon = vim.fn.nr2char

-- ============================================================
-- 01. PALETA DE COLORES
-- ============================================================

local function lalex_colors()

  local hl = vim.api.nvim_set_hl

  -- Logotipo principal
  hl(0, 'DashboardHeader', {
    fg = '#7AA2F7',
    bold = true,
  })

  -- Iconos del menú
  hl(0, 'DashboardIcon', {
    fg = '#7DCFFF',
    bold = true,
  })

  -- Descripción de las opciones
  hl(0, 'DashboardDesc', {
    fg = '#C0CAF5',
  })

  -- Teclas de acceso rápido
  hl(0, 'DashboardKey', {
    fg = '#FF9E64',
    bold = true,
  })

  -- Pie de página
  hl(0, 'DashboardFooter', {
    fg = '#8494B8',
    italic = true,
  })

end

lalex_colors()

-- Conservar los colores al cambiar el esquema de Neovim

vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup(
    'LalexDashboardColors',
    { clear = true }
  ),
  callback = lalex_colors,
})

-- ============================================================
-- 02. GESTIÓN DE SESIONES
-- ============================================================

local session_path =
  vim.fn.stdpath('data') .. '/lalex_session.vim'

-- Guardar sesión actual

vim.api.nvim_create_user_command('LalexSaveSession', function()

  vim.cmd(
    'mksession! ' .. vim.fn.fnameescape(session_path)
  )

  vim.notify(
    'LALEX - Sesión guardada correctamente',
    vim.log.levels.INFO
  )

end, { force = true })

-- Restaurar última sesión guardada

vim.api.nvim_create_user_command('LalexLoadSession', function()

  if vim.fn.filereadable(session_path) == 1 then

    vim.cmd(
      'source ' .. vim.fn.fnameescape(session_path)
    )

  else

    vim.notify(
      'LALEX - No existe una sesión guardada',
      vim.log.levels.WARN
    )

  end

end, { force = true })

-- ============================================================
-- 03. DOCUMENTOS LATEX
-- ============================================================

vim.api.nvim_create_user_command('LalexFindTex', function()

  if vim.fn.executable('rg') ~= 1 then

    vim.notify(
      'LALEX - Se requiere Ripgrep (rg)',
      vim.log.levels.WARN
    )

    return

  end

  require('telescope.builtin').find_files({
    prompt_title = 'LALEX - Documentos LaTeX',
    find_command = {
      'rg',
      '--files',
      '-g',
      '*.tex',
    },
  })

end, { force = true })

-- ============================================================
-- 04. CONFIGURACIÓN DE NEOVIM
-- ============================================================

vim.api.nvim_create_user_command('LalexConfig', function()

  local config_path = vim.env.MYVIMRC

  if not config_path or config_path == '' then
    config_path = vim.fn.stdpath('config') .. '/init.lua'
  end

  vim.cmd(
    'edit ' .. vim.fn.fnameescape(config_path)
  )

end, { force = true })

-- ============================================================
-- 05. CONSTRUCTOR DE OPCIONES DEL MENÚ
-- ============================================================

local function item(glyph, description, key, action)

  local width = 34

  local padding = math.max(
    1,
    width - vim.fn.strdisplaywidth(description)
  )

  return {

    icon = icon(glyph) .. '  ',
    icon_hl = 'DashboardIcon',

    desc = description .. string.rep(' ', padding),
    desc_hl = 'DashboardDesc',

    key = key,
    key_hl = 'DashboardKey',
    key_format = ' [%s]',

    action = action,

  }

end

-- ============================================================
-- 06. LALEX - DASHBOARD PRINCIPAL
-- ============================================================

db.setup({

  theme = 'doom',

  hide = {
    statusline = true,
    tabline = true,
    winbar = true,
  },

  config = {

    vertical_center = true,

    -- ========================================================
    -- CABECERA
    -- ========================================================

    header = {

      '',
      '',
      '██╗       █████╗  ██╗      ███████╗ ██╗  ██╗',
      '██║      ██╔══██╗ ██║      ██╔════╝ ╚██╗██╔╝',
      '██║      ███████║ ██║      █████╗    ╚███╔╝ ',
      '██║      ██╔══██║ ██║      ██╔══╝    ██╔██╗ ',
      '███████╗ ██║  ██║ ███████╗ ███████╗ ██╔╝ ██╗',
      '╚══════╝ ╚═╝  ╚═╝ ╚══════╝ ╚══════╝ ╚═╝  ╚═╝',
      '',
      'LINEAR ALGEBRA EXECUTION',
      '────────────────────────────────────────────',
      'Structural Analysis & Design',
      '',
      '',

    },

    -- ========================================================
    -- MENÚ PRINCIPAL
    -- ========================================================

    center = {

      -- Restaurar sesión

      item(
        0xf464,
        'Restaurar sesión',
        's',
        'LalexLoadSession'
      ),

      -- Archivos recientes

      item(
        0xf179b,
        'Archivos recientes',
        'r',
        'Telescope oldfiles'
      ),

      -- Buscar archivo

      item(
        0xf002,
        'Buscar archivo',
        'f',
        'Telescope find_files'
      ),

      -- Explorador de archivos

      item(
        0xf07b,
        'Explorador de archivos',
        'e',
        'Telescope file_browser'
      ),

      -- Buscar texto

      item(
        0xf19a,
        'Buscar texto',
        'w',
        'Telescope live_grep'
      ),

      -- Nuevo archivo

      item(
        0xf15b,
        'Nuevo archivo',
        'n',
        'enew'
      ),

      -- Documentos LaTeX

      item(
        0xe69b,
        'Documentos LaTeX',
        't',
        'LalexFindTex'
      ),

      -- Configuración de Neovim

      item(
        0xe615,
        'Configuración',
        'c',
        'LalexConfig'
      ),

      -- Salir de Neovim

      item(
        0xf426,
        'Salir',
        'q',
        'qa'
      ),

    },

    -- ========================================================
    -- PIE DE PÁGINA
    -- ========================================================

    footer = {

      '',
      '────────────────────────────────────────────',
      '',
      'LALEX  ·  Neovim  ·  LaTeX',
      '',
      'Developed by B. L. Jaramillo M.',
      '',

    },

  },

})

-- ============================================================
-- 07. ATAJOS DE TECLADO PARA SESIONES
-- ============================================================

vim.keymap.set('n', '<leader>ss', '<cmd>LalexSaveSession<CR>', {
  silent = true,
  desc = 'LALEX - Guardar sesión',
})

vim.keymap.set('n', '<leader>sl', '<cmd>LalexLoadSession<CR>', {
  silent = true,
  desc = 'LALEX - Restaurar sesión',
})

-- ============================================================
-- END OF LALEX DASHBOARD
-- ============================================================