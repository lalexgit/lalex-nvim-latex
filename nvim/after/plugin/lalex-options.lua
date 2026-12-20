-- ============================================================
-- LALEX · after/plugin/lalex-options.lua
-- Se ejecuta después de todos los plugins. vim-sensible fija
-- scrolloff=1 / sidescrolloff=2 al cargarse; aquí se restauran los valores
-- de la interfaz de ingeniería definidos en lua/settings.lua.
-- ============================================================

vim.o.scrolloff = 6
vim.o.sidescrolloff = 4
