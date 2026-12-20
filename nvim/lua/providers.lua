-- ============================================================
-- LALEX · Proveedores y plugins de runtime (rendimiento en Windows)
-- Se carga al inicio de init.lua, antes que cualquier plugin.
-- ============================================================

-- Proveedores innecesarios: evitar su búsqueda al arrancar
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0   -- copilot.vim usa su propio Node, no el proveedor

-- Python 3 sí se usa (UltiSnips). Fijar el ejecutable evita que Neovim
-- recorra el PATH buscando python3/python en cada arranque.
if vim.fn.executable('python') == 1 then
  vim.g.python3_host_prog = 'python'
end

-- Plugins de runtime que LALEX no usa
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_2html_plugin = 1
vim.g.loaded_getscript = 1
vim.g.loaded_getscriptPlugin = 1
vim.g.loaded_gzip = 1
vim.g.loaded_logiPat = 1
vim.g.loaded_rrhelper = 1
vim.g.loaded_tar = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_vimball = 1
vim.g.loaded_vimballPlugin = 1
vim.g.loaded_zip = 1
vim.g.loaded_zipPlugin = 1

-- netrw: nvim-tree lo reemplaza (hijack_netrw)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_netrwSettings = 1
vim.g.loaded_netrwFileHandlers = 1

-- NO desactivar: matchparen (resaltado de pares), spellfile (descarga de
-- diccionarios `es` al activar la ortografía) ni la detección de filetypes.
