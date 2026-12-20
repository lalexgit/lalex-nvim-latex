-- Compatibilidad Neovim 0.13+
vim.tbl_islist = vim.tbl_islist or vim.islist
vim.tbl_add_reverse_lookup = vim.tbl_add_reverse_lookup or function(o)
  for _, k in ipairs(vim.tbl_keys(o)) do o[o[k]] = k end
  return o
end
vim.deprecate = function() end

local function safe_require(module)
  local ok, err = pcall(require, module)
  if not ok then
    vim.notify("Error loading module: " .. module .. "\n\n" .. err, vim.log.levels.ERROR)
  end
end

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
safe_require('mappings')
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

-- Elimina warnings de deprecación
vim.deprecate = function() end

-- ---------------------------
-- CONFIGURACIÓN DE VIMTEX
-- ---------------------------

-- Establece el motor por defecto si no se especifica con % !TEX program = ...
vim.g.vimtex_compiler_latexmk_engines = {
  _ = '-pdf',          -- Por defecto: PDFLaTeX
  pdflatex = '-pdf',
  lualatex = '-lualatex',
  xelatex = '-xelatex',
}

-- Permite cambiar de motor con comentarios al inicio del archivo TeX:
-- Ejemplo: % !TEX program = lualatex

-- Habilita el uso de 'nvr' si usas Neovim con soporte para interacción externa (opcional pero recomendado)
vim.g.vimtex_compiler_progname = 'nvr'

-- Si usas biblatex + biber, descomenta esta línea:
-- vim.g.vimtex_compiler_bib_engine = 'biber'

-- Para ver la salida de errores en una ventana separada si lo deseas:
vim.g.vimtex_quickfix_mode = 2

-- Abrir visor PDF automáticamente (puedes personalizar según tu visor)
-- vim.g.vimtex_view_method = 'zathura' -- o 'sumatrapdf', 'skim', etc.

-- Muestra los logs y salida de compilación en flotante (opcional)
vim.g.vimtex_compiler_callback_hooks = {
  function(status)
    if not status.success then
      vim.cmd("copen")
    end
  end
}
