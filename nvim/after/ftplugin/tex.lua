-- ============================================================
-- LALEX · after/ftplugin/tex.lua
-- Opciones locales de cada buffer LaTeX. Se ejecuta después de VimTeX,
-- por lo que estos valores prevalecen.
-- ============================================================

local opt = vim.opt_local

-- Conceal: símbolos legibles; la línea del cursor siempre se despliega
-- (concealcursor vacío) para editar matrices y ecuaciones sin tropiezos.
-- <leader>lx alterna entre conceal y código completo.
opt.conceallevel = 2
opt.concealcursor = ''

-- Párrafos largos: ajuste visual limpio, sin cortes duros
opt.wrap = true
opt.linebreak = true
opt.breakindent = true
opt.textwidth = 0

-- Ortografía en español (se activa con <leader>ls)
opt.spelllang = 'es'
