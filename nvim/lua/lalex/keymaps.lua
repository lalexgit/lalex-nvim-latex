-- ============================================================
-- LALEX · Arquitectura central de atajos  (<leader> = Espacio)
--
-- Fuente única de verdad: cada atajo se declara UNA vez en M.spec con su
-- descripción en español. Con esa misma tabla se generan:
--   · los keymaps reales (vim.keymap.set + desc)
--   · la hoja de ayuda flotante (:LalexHelp, <leader>?)
--   · las descripciones de vim-which-key
--   · docs/ATAJOS.md (ver lalex.help.markdown)
--
-- Entradas con `doc = true` documentan atajos definidos en otro lugar
-- (LSP al adjuntarse, nvim-tree, vim-floaterm, scripts .vim, plugins).
-- ============================================================

local tex = require('lalex.tex')

local M = {}

-- ------------------------------------------------------------
-- Utilidades
-- ------------------------------------------------------------

local function vimtex_cmd(cmd)
  return function()
    if vim.b.vimtex then
      vim.cmd(cmd)
    else
      vim.notify('Disponible solo en documentos LaTeX (VimTeX)', vim.log.levels.WARN, { title = 'LALEX' })
    end
  end
end

local function telescope(picker, opts)
  return function()
    require('telescope.builtin')[picker](opts or {})
  end
end

-- Cierra la ventana actual; si es la última ventana normal, sale de Neovim
-- (equivale a :quit, que pide confirmación si hay cambios sin guardar).
local function close_window()
  local normal = 0
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == '' then normal = normal + 1 end
  end
  vim.cmd(normal > 1 and 'close' or 'quit')
end

-- ------------------------------------------------------------
-- Categorías (orden de la hoja de ayuda)
-- ------------------------------------------------------------

M.groups = {
  { id = 'basics',  title = 'Navegación, búsqueda y edición básica' },
  { id = 'latex',   title = 'VimTeX / LaTeX' },
  { id = 'figs',    title = 'Figuras, Illustrator y herramientas externas' },
  { id = 'search',  title = 'Navegación y búsqueda (Telescope)' },
  { id = 'edit',    title = 'Edición rápida: tablas, matrices y texto' },
  { id = 'windows', title = 'Ventanas y buffers' },
  { id = 'general', title = 'General y sesiones' },
  { id = 'lsp',     title = 'LSP y diagnósticos (TexLab)' },
  { id = 'tpl',     title = 'Proyecto de libros/problemas (keystemplatelatex.vim)' },
  { id = 'plugins', title = 'Snippets, completado y terminal' },
}

-- Prefijos de <leader> para which-key
M.leader_groups = {
  l = '+LaTeX',
  f = '+buscar',
  i = '+insertar',
  s = '+sesión',
  d = '+diagnósticos',
}

-- ------------------------------------------------------------
-- Especificación de atajos
-- ------------------------------------------------------------
-- mode: 'n' normal · 'i' inserción · 'x' visual · tabla para varios
-- opts: opciones extra para vim.keymap.set

M.spec = {
  -- ============ Guía rápida (atajos nativos de Neovim) ============
  { group = 'basics', doc = true, mode = 'n', lhs = '<C-h> · <C-j> · <C-k> · <C-l>',
    desc = 'Cambiar de panel: izquierda · abajo · arriba · derecha (p. ej. al quickfix)' },
  { group = 'basics', doc = true, mode = 'n', lhs = ':N · NG',
    desc = 'Ir a la línea N (:120 o 120G) · gg inicio · G final' },
  { group = 'basics', doc = true, mode = 'n', lhs = '/texto · ?texto',
    desc = 'Buscar hacia abajo / arriba en la caja flotante (Enter confirma)' },
  { group = 'basics', doc = true, mode = 'n', lhs = 'n · N · <Esc>',
    desc = 'Coincidencia siguiente · anterior · quitar resaltado' },
  { group = 'basics', doc = true, mode = 'n', lhs = ':bp · :bn · <C-6> · :bd',
    desc = 'Buffers abiertos: anterior · siguiente · alternar con el último · cerrar' },
  { group = 'basics', doc = true, mode = 'n', lhs = '<leader>ff · <leader>fw',
    desc = 'Telescope: buscar archivos · buscar texto en el proyecto' },
  { group = 'basics', doc = true, mode = { 'n', 'i' }, lhs = 'i · <Esc>',
    desc = 'Entrar en modo inserción · volver a modo normal' },
  { group = 'basics', doc = true, mode = 'n', lhs = 'dd · u · <C-r>',
    desc = 'Borrar línea · deshacer · rehacer' },
  { group = 'basics', doc = true, mode = 'n', lhs = ':w · <leader>w',
    desc = 'Guardar el archivo' },
  { group = 'basics', doc = true, mode = 'n', lhs = ':Pac… · Tab · Enter',
    desc = 'Línea de comandos con sugerencias en vivo (sin distinguir mayúsculas)' },
  { group = 'basics', doc = true, mode = 'n', lhs = ':cclose',
    desc = 'Cerrar el panel quickfix de VimTeX (abrirlo: Espacio le)' },
  { group = 'basics', doc = true, mode = 'n', lhs = '<leader>lc',
    desc = 'Compilar el documento (pulsar otra vez = detener)' },

  -- ======================= VimTeX / LaTeX =======================
  { group = 'latex', mode = 'n', lhs = '<leader>lc', rhs = vimtex_cmd('VimtexCompile'),
    desc = 'Compilar (latexmk continuo; repetir = detener)' },
  { group = 'latex', mode = 'n', lhs = '<leader>lv', rhs = vimtex_cmd('VimtexView'),
    desc = 'Ver PDF en SumatraPDF (forward search)' },
  { group = 'latex', mode = 'n', lhs = '<leader>lt', rhs = vimtex_cmd('VimtexTocToggle'),
    desc = 'Índice: capítulos, secciones, figuras y tablas' },
  { group = 'latex', mode = 'n', lhs = '<leader>le', rhs = vimtex_cmd('VimtexErrors'),
    desc = 'Errores y avisos de compilación (quickfix)' },
  { group = 'latex', mode = 'n', lhs = '<leader>lk', rhs = vimtex_cmd('VimtexClean'),
    desc = 'Limpiar archivos auxiliares (.aux, .log, …)' },
  { group = 'latex', mode = 'n', lhs = '<leader>lx', rhs = tex.toggle_conceal,
    desc = 'Alternar conceal (símbolos ↔ código LaTeX)' },
  { group = 'latex', mode = 'n', lhs = '<leader>ls', rhs = tex.toggle_spell,
    desc = 'Alternar ortografía en español (es)' },
  { group = 'latex', mode = 'n', lhs = '<leader>if', rhs = tex.insert_figure,
    desc = 'Insertar entorno figure → Figuras/… (listo para Alt+f)' },
  { group = 'latex', doc = true, mode = 'n', lhs = '\\ll · \\lv · \\lt …',
    desc = 'Atajos nativos de VimTeX (<localleader> = \\), intactos' },

  -- ============ Figuras, Illustrator y herramientas ============
  { group = 'figs', mode = 'n', lhs = '<A-f>', rhs = tex.open_illustrator,
    desc = 'Abrir/crear en Illustrator la figura de la línea (Figuras\\) y guardar' },
  { group = 'figs', mode = 'i', lhs = '<A-f>', rhs = '<Esc><Cmd>lua require("lalex.tex").open_illustrator()<CR>',
    desc = 'Abrir/crear en Illustrator la figura de la línea (Figuras\\) y guardar' },
  { group = 'figs', mode = 'n', lhs = '<C-A-l>',
    rhs = [[:w<CR>:silent execute '!latexindent -w ' . shellescape(expand('%:p'))<CR>:e<CR>]],
    desc = 'Guardar e indentar con latexindent (en I vuelve a inserción)' },
  { group = 'figs', mode = 'i', lhs = '<C-A-l>',
    rhs = [[<Esc>:w<CR>:silent execute '!latexindent -w ' . shellescape(expand('%:p'))<CR>:e<CR>i]],
    desc = 'Guardar e indentar con latexindent (en I vuelve a inserción)' },
  { group = 'figs', mode = 'n', lhs = '<A-g>',
    rhs = [[:silent execute '!python -m pdf2img convert ' . shellescape(expand('%:p'))<CR>]],
    desc = 'Convertir PDF a imágenes (pdf2img; en I además guarda)' },
  { group = 'figs', mode = 'i', lhs = '<A-g>',
    rhs = [[<Esc>:silent execute '!python -m pdf2img convert ' . shellescape(expand('%:p'))<CR>:w<CR>]],
    desc = 'Convertir PDF a imágenes (pdf2img; en I además guarda)' },
  { group = 'figs', mode = 'n', lhs = '<A-c>',
    rhs = [[:silent execute '.!python -m gestor-archivos-latex create ' . shellescape(getline('.')) . ' ' . shellescape(expand('%:p:h'))<CR>:w<CR>]],
    desc = 'Crear archivo LaTeX desde la línea (gestor-archivos-latex)' },
  { group = 'figs', mode = 'n', lhs = '<A-e>',
    rhs = [[:silent execute '!python -m gestor-archivos-latex edit ' . shellescape(getline('.')) . ' ' . shellescape(expand('%:p:h'))<CR>:w<CR>]],
    desc = 'Editar archivo LaTeX de la línea (gestor-archivos-latex)' },
  { group = 'figs', mode = 'n', lhs = '<A-m>',
    rhs = [[:w<CR>:execute '!python -m gestor-archivos-latex compilepreamble ' . shellescape(expand('%:p'))<CR>]],
    opts = { silent = false },
    desc = 'Precompilar el preámbulo (gestor-archivos-latex)' },

  -- ================ Navegación y búsqueda ================
  { group = 'search', mode = 'n', lhs = '<leader>ff', rhs = telescope('find_files'),
    desc = 'Buscar archivos' },
  { group = 'search', mode = 'n', lhs = '<leader>fw', rhs = telescope('live_grep'),
    desc = 'Buscar texto en el proyecto (grep)' },
  { group = 'search', mode = 'n', lhs = '<leader>fb', rhs = '<cmd>NvimTreeFindFileToggle<CR>',
    desc = 'Explorador de archivos (nvim-tree)' },
  { group = 'search', mode = 'n', lhs = '<leader>fh', rhs = telescope('oldfiles'),
    desc = 'Archivos recientes' },
  { group = 'search', mode = 'n', lhs = '<leader>fl', rhs = tex.find_labels,
    desc = 'Buscar \\label{} y encabezados \\section… en el proyecto' },

  -- ================= Edición rápida =================
  { group = 'edit', mode = 'n', lhs = '<A-j>', rhs = [[<cmd>silent! execute 'move .+' . v:count1<CR>]],
    desc = 'Mover línea / bloque seleccionado abajo' },
  { group = 'edit', mode = 'n', lhs = '<A-k>', rhs = [[<cmd>silent! execute 'move .-' . (v:count1 + 1)<CR>]],
    desc = 'Mover línea / bloque seleccionado arriba' },
  { group = 'edit', mode = 'x', lhs = '<A-j>', rhs = [[:<C-u>silent! '<,'>move '>+1<CR>gv]],
    desc = 'Mover línea / bloque seleccionado abajo' },
  { group = 'edit', mode = 'x', lhs = '<A-k>', rhs = [[:<C-u>silent! '<,'>move '<-2<CR>gv]],
    desc = 'Mover línea / bloque seleccionado arriba' },
  { group = 'edit', mode = 'x', lhs = '<', rhs = '<gv', desc = 'Reducir sangría manteniendo la selección' },
  { group = 'edit', mode = 'x', lhs = '>', rhs = '>gv', desc = 'Aumentar sangría manteniendo la selección' },
  { group = 'edit', mode = 'n', lhs = '<Esc>', rhs = '<cmd>nohlsearch<CR>', desc = 'Limpiar resaltado de búsqueda' },
  { group = 'edit', mode = 'n', lhs = 'tt', rhs = ':t.<CR>$', desc = 'Duplicar línea' },
  { group = 'edit', mode = 'n', lhs = 'J', rhs = 'mzJ`z', desc = 'Unir líneas sin mover el cursor' },
  { group = 'edit', mode = 'n', lhs = '<A-U>', rhs = 'gewvgUwb', desc = 'Primera letra de la palabra en MAYÚSCULA' },
  { group = 'edit', mode = 'n', lhs = '<A-u>', rhs = 'gewvguwb', desc = 'Primera letra de la palabra en minúscula' },
  { group = 'edit', mode = 'n', lhs = '<C-c>', rhs = '"+yy', desc = 'Copiar línea / selección al portapapeles del sistema' },
  { group = 'edit', mode = 'x', lhs = '<C-c>', rhs = '"+y', desc = 'Copiar línea / selección al portapapeles del sistema' },
  { group = 'edit', mode = 'n', lhs = '<C-x>', rhs = '"+dd', desc = 'Cortar línea / selección al portapapeles' },
  { group = 'edit', mode = 'x', lhs = '<C-x>', rhs = '"+d', desc = 'Cortar línea / selección al portapapeles' },
  { group = 'edit', mode = { 'n', 'x' }, lhs = '<C-p>', rhs = '"+p', desc = 'Pegar desde el portapapeles' },
  { group = 'edit', doc = true, mode = 'x', lhs = 'bf · it',
    desc = 'Envolver selección con {\\bfseries …} / {\\itshape …} (ftplugin/tex.vim)' },
  { group = 'edit', mode = 'x', lhs = '<leader>a',
    rhs = [[y:let @z=@"<CR>gvc\answerinline{<C-R>z}<Esc>]],
    desc = 'Envolver selección con \\answerinline{…}' },

  -- ================ Ventanas y buffers ================
  { group = 'windows', mode = 'n', lhs = '<C-h>', rhs = '<C-w>h', desc = 'Ir a la ventana izquierda' },
  { group = 'windows', mode = 'n', lhs = '<C-j>', rhs = '<C-w>j', desc = 'Ir a la ventana inferior' },
  { group = 'windows', mode = 'n', lhs = '<C-k>', rhs = '<C-w>k', desc = 'Ir a la ventana superior' },
  { group = 'windows', mode = 'n', lhs = '<C-l>', rhs = '<C-w>l', desc = 'Ir a la ventana derecha' },
  { group = 'windows', mode = 'n', lhs = '<C-Up>', rhs = '<cmd>resize +2<CR>', desc = 'Aumentar altura de la ventana' },
  { group = 'windows', mode = 'n', lhs = '<C-Down>', rhs = '<cmd>resize -2<CR>', desc = 'Reducir altura de la ventana' },
  { group = 'windows', mode = 'n', lhs = '<C-Left>', rhs = '<cmd>vertical resize -2<CR>', desc = 'Reducir ancho de la ventana' },
  { group = 'windows', mode = 'n', lhs = '<C-Right>', rhs = '<cmd>vertical resize +2<CR>', desc = 'Aumentar ancho de la ventana' },
  { group = 'windows', mode = 'n', lhs = '<S-h>', rhs = '<cmd>BufferPrevious<CR>', desc = 'Buffer anterior (barbar)' },
  { group = 'windows', mode = 'n', lhs = '<S-l>', rhs = '<cmd>BufferNext<CR>', desc = 'Buffer siguiente (barbar)' },
  { group = 'windows', mode = 'n', lhs = '<leader>q', rhs = close_window, desc = 'Cerrar ventana' },

  -- ================ General y sesiones ================
  { group = 'general', mode = 'n', lhs = '<leader>?', rhs = '<cmd>LalexHelp<CR>', desc = 'Hoja de atajos LALEX (:LalexHelp)' },
  { group = 'general', mode = 'n', lhs = '<leader>w', rhs = '<cmd>write<CR>', desc = 'Guardar archivo' },
  { group = 'general', mode = 'n', lhs = '<C-s>', rhs = ':w!<CR>', desc = 'Guardar (forzado; en I sale de inserción)' },
  { group = 'general', mode = 'i', lhs = '<C-s>', rhs = '<Esc>:w!<CR>', desc = 'Guardar (forzado; en I sale de inserción)' },
  { group = 'general', mode = 'n', lhs = 'q', rhs = ':x!<CR>', desc = 'Guardar si hay cambios y cerrar ventana' },
  { group = 'general', mode = 'n', lhs = 'Q', rhs = ':q!<CR>', desc = 'Cerrar ventana sin guardar' },
  { group = 'general', mode = 'n', lhs = '<leader>ss', rhs = '<cmd>LalexSaveSession<CR>', desc = 'Guardar sesión' },
  { group = 'general', mode = 'n', lhs = '<leader>sl', rhs = '<cmd>LalexLoadSession<CR>', desc = 'Restaurar sesión' },
  { group = 'general', doc = true, mode = 'n', lhs = '<leader>e · h · v · T',
    desc = 'which-key: explorador · split abajo · split derecha · :Rg' },
  { group = 'general', doc = true, mode = 'n', lhs = '<leader>b… · <leader>t…',
    desc = 'which-key: buffers/pestañas · terminales flotantes' },

  -- ================ LSP (lua/lsp/mappings.lua) ================
  { group = 'lsp', doc = true, mode = 'n', lhs = 'gd · gD · gi', desc = 'Ir a definición · declaración · implementación' },
  { group = 'lsp', doc = true, mode = 'n', lhs = 'gr', desc = 'Referencias (p. ej. usos de un \\label)' },
  { group = 'lsp', doc = true, mode = 'n', lhs = 'K · gK', desc = 'Documentación flotante · firma' },
  { group = 'lsp', doc = true, mode = 'n', lhs = '<leader>do', desc = 'Diagnóstico de la línea' },
  { group = 'lsp', doc = true, mode = 'n', lhs = '<leader>d[ · <leader>d]', desc = 'Diagnóstico anterior · siguiente' },
  { group = 'lsp', doc = true, mode = 'n', lhs = '<leader>dd', desc = 'Lista de diagnósticos (Telescope)' },

  -- ====== Proyecto de libros/problemas (plugin/keystemplatelatex.vim) ======
  { group = 'tpl', doc = true, mode = 'n', lhs = 'lp', desc = 'Ir a problemas propuestos (PP) del \\chapterfile' },
  { group = 'tpl', doc = true, mode = 'n', lhs = 'lr', desc = 'Ir a problemas resueltos (PR) del \\chapterfile' },
  { group = 'tpl', doc = true, mode = 'n', lhs = 'lf', desc = 'Ir al formulario del \\chapterfile' },
  { group = 'tpl', doc = true, mode = 'n', lhs = 'ld', desc = 'Abrir el archivo del comando de la línea (\\usarproblema, …)' },

  -- ================ Snippets, completado y terminal ================
  { group = 'plugins', doc = true, mode = 'i', lhs = '<Tab>', desc = 'UltiSnips: expandir snippet / saltar al siguiente campo' },
  { group = 'plugins', doc = true, mode = 'i', lhs = '<S-Tab>', desc = 'Completado: anterior · UltiSnips: campo anterior' },
  { group = 'plugins', doc = true, mode = 'i', lhs = '<C-Space> · <CR>', desc = 'Completado: abrir menú · confirmar' },
  { group = 'plugins', doc = true, mode = 'i', lhs = '<C-j> · <C-t> · <C-g>', desc = 'Copilot: aceptar · siguiente · anterior' },
  { group = 'plugins', doc = true, mode = 'n', lhs = '<F1> · <F2> · <F3> · <F4>', desc = 'Floaterm: alternar · siguiente · anterior · nueva' },
}

-- ------------------------------------------------------------
-- Aplicación
-- ------------------------------------------------------------

function M.setup()
  for _, map in ipairs(M.spec) do
    if not map.doc then
      local opts = vim.tbl_extend('force', { silent = true, desc = map.desc }, map.opts or {})
      vim.keymap.set(map.mode, map.lhs, map.rhs, opts)
    end
  end
end

-- ------------------------------------------------------------
-- vim-which-key
-- ------------------------------------------------------------
-- vim-which-key (liuchengxu) toma la `desc` de un mapeo como si fuera su
-- {rhs} y, al elegirlo desde el menú, la envía con feedkeys(): «Compilar
-- (latexmk…)» acababa escrito en el buffer. Por eso NINGUNA entrada se
-- registra como descripción suelta: cada hoja es [':LalexKey <teclas>', desc]
-- y :LalexKey ejecuta el mapeo real (callback Lua o {rhs}) resuelto con
-- maparg() en el momento, de modo que también respeta los mapeos
-- buffer-local (.tex, LSP).

-- Ejecuta el mapeo normal <leader>{keys} (keys en notación <…>, p. ej. 'lc').
function M.run(keys)
  local lhs = '<leader>' .. keys
  local m = vim.fn.maparg(lhs, 'n', false, true)
  if vim.tbl_isempty(m) then
    vim.notify('Sin atajo para ' .. lhs:gsub('<leader>', 'Espacio '), vim.log.levels.WARN, { title = 'LALEX' })
    return
  end
  if m.callback then
    local ok, res = pcall(m.callback)
    if not ok then
      vim.notify(tostring(res), vim.log.levels.ERROR, { title = 'LALEX · ' .. lhs })
    elseif m.expr == 1 and type(res) == 'string' and res ~= '' then
      local feed = m.replace_keycodes == 1 and vim.keycode(res) or res
      vim.api.nvim_feedkeys(feed, m.noremap == 1 and 'n' or 'm', false)
    end
    return
  end
  local rhs = (m.rhs or ''):gsub('<SID>', '<SNR>' .. tostring(m.sid) .. '_')
  if m.expr == 1 then rhs = vim.fn.eval(rhs) end
  if rhs ~= '' then
    vim.api.nvim_feedkeys(vim.keycode(rhs), m.noremap == 1 and 'n' or 'm', false)
  end
end

vim.api.nvim_create_user_command('LalexKey', function(o) M.run(o.args) end, {
  nargs = 1,
  desc = 'Ejecutar el atajo <leader>{teclas} (usado por vim-which-key)',
})

-- Divide 'd[' / '<Tab>x' en teclas sueltas, como hace vim-which-key.
local function tokens(s)
  local t, i = {}, 1
  while i <= #s do
    local special = s:match('^<[^<>]+>', i)
    local ch = special or vim.fn.strcharpart(s:sub(i), 0, 1)
    table.insert(t, ch)
    i = i + #ch
  end
  return t
end

-- Lista {teclas → desc} de todos los mapeos normales <leader>… visibles en el
-- buffer actual (globales + buffer-local), con la desc de M.spec si existe.
local function leader_maps()
  local leader = vim.g.mapleader or '\\'
  local lead = vim.fn.keytrans(leader)
  local found = {}
  local function collect(list)
    for _, m in ipairs(list) do
      local lhs = vim.fn.keytrans(vim.keycode(m.lhs))
      if lhs:sub(1, #lead) == lead and #lhs > #lead
          and not lhs:find('<Plug>', 1, true) and not lhs:find('<SNR>', 1, true) then
        local keys = lhs:sub(#lead + 1)
        found[keys] = m.desc or found[keys] or m.rhs or keys
      end
    end
  end
  collect(vim.api.nvim_get_keymap('n'))
  collect(vim.api.nvim_buf_get_keymap(0, 'n')) -- buffer-local tiene prioridad
  for _, map in ipairs(M.spec) do
    local keys = not map.doc and map.lhs:match('^<leader>(.+)$')
    local modes = type(map.mode) == 'table' and map.mode or { map.mode }
    if keys and vim.tbl_contains(modes, 'n') and found[keys] then
      found[keys] = map.desc
    end
  end
  return found
end

-- Diccionario para vim-which-key. Se regenera cada vez que se abre el menú
-- (ver plugin/which_keys.vim) para incluir los mapeos buffer-local.
function M.which_key_map()
  local wk = {}
  for prefix, name in pairs(M.leader_groups) do
    wk[prefix] = { name = name }
  end
  for keys, desc in pairs(leader_maps()) do
    local t = tokens(keys)
    local node = wk
    for i = 1, #t - 1 do
      if type(node[t[i]]) ~= 'table' or node[t[i]][1] then
        node[t[i]] = { name = '+' .. table.concat(t, '', 1, i) }
      end
      node = node[t[i]]
    end
    local last = t[#t]
    if not (type(node[last]) == 'table' and node[last].name) then
      node[last] = { ':LalexKey ' .. keys, desc }
    end
  end
  return wk
end

M.setup()

return M
