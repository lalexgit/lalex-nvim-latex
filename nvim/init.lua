-- ============================================================
-- LALEX · init.lua  (Neovim 0.13+ · Windows · packer.nvim)
-- ============================================================

-- ------------------------------------------------------------
-- 00. COMPATIBILIDAD Neovim 0.13+
-- ------------------------------------------------------------
-- Polyfills para plugins de terceros que aún llaman APIs retiradas.
-- El código propio de LALEX no las usa.
vim.tbl_islist = vim.tbl_islist or vim.islist
vim.tbl_add_reverse_lookup = vim.tbl_add_reverse_lookup or function(o)
  for _, k in ipairs(vim.tbl_keys(o)) do o[o[k]] = k end
  return o
end

-- Silencia avisos de deprecación SOLO cuando provienen de plugins de
-- terceros (pack/*). Si el código de la configuración propia usa una API
-- deprecada, el aviso se sigue mostrando.
do
  local real_deprecate = vim.deprecate
  local config_dir = vim.fs.normalize(vim.fn.stdpath('config')):lower()
  vim.deprecate = function(...)
    -- Primer marco que no pertenece al runtime de Neovim = quién llamó.
    for level = 2, 10 do
      local info = debug.getinfo(level, 'S')
      if not info then break end
      local src = info.source or ''
      if src:sub(1, 1) == '@' then
        local path = vim.fs.normalize(src:sub(2)):lower()
        local is_runtime = path:match('^vim/') or path:find('/runtime/lua/', 1, true)
        if not is_runtime then
          if path:find(config_dir, 1, true) then
            return real_deprecate(...)
          end
          return nil
        end
      end
    end
    return nil
  end
end

-- ------------------------------------------------------------
-- 01. CARGA DE MÓDULOS
-- ------------------------------------------------------------
local function safe_require(module)
  local ok, err = pcall(require, module)
  if not ok then
    vim.notify('Error loading module: ' .. module .. '\n\n' .. err, vim.log.levels.ERROR)
  end
end

-- Antes que nada: <leader> y proveedores (rendimiento de arranque).
vim.g.mapleader = ' '
safe_require('providers')

safe_require('plugins')
safe_require('treesitter-config')
safe_require('dashboard-config')
safe_require('tokyonight-config')
safe_require('floaterm')
safe_require('babar')
safe_require('telescope-config')
safe_require('autosave')
safe_require('icons')
safe_require('nvim-tree-config')
safe_require('gitsigns-config')
safe_require('utils')
safe_require('settings')
safe_require('lalex.keymaps')   -- todos los atajos (antes mappings.lua + plugin/mappings.vim)
safe_require('lalex.help')
safe_require('gui')
safe_require('autopairs-config')
safe_require('lsp')
safe_require('colorizer-config')
safe_require('indentline')
safe_require('config-notify')
safe_require('lualine-config')
safe_require('config-noice')
safe_require('devscript')
safe_require('latextoillustrator')
safe_require('transparent-config')

-- ------------------------------------------------------------
-- 02. VIMTEX (motores; el resto vive en plugin/vimtex.vim)
-- ------------------------------------------------------------
-- Motor por defecto si no se especifica con % !TEX program = ...
vim.g.vimtex_compiler_latexmk_engines = {
  _ = '-pdf',          -- Por defecto: PDFLaTeX
  pdflatex = '-pdf',
  lualatex = '-lualatex',
  xelatex = '-xelatex',
}
-- Permite cambiar de motor con comentarios al inicio del archivo TeX:
-- Ejemplo: % !TEX program = lualatex

-- Si usas biblatex + biber, descomenta esta línea:
-- vim.g.vimtex_compiler_bib_engine = 'biber'

-- Nota: `g:vimtex_compiler_callback_hooks` y `g:vimtex_compiler_progname`
-- fueron retiradas por VimTeX. La ventana quickfix se abre sola ante
-- errores (g:vimtex_quickfix_mode en plugin/vimtex.vim).
