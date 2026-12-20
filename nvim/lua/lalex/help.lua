-- ============================================================
-- LALEX · Hoja de atajos (:LalexHelp, <leader>?)
-- Ventana flotante centrada, cerrable con q o Esc. El contenido se genera
-- desde lalex.keymaps.spec, así que siempre refleja la configuración real.
-- ============================================================

local keymaps = require('lalex.keymaps')

local M = {}

-- Snippets estructurales (UltiSnips/tex/ingenieria_estructural.snippets)
-- y los existentes más usados para matrices/figuras.
M.snippets = {
  { trigger = 'bmat · pmat', ctx = 'auto', desc = 'Matriz bmatrix / pmatrix (existentes, se expanden al escribir)' },
  { trigger = 'Kmat', ctx = 'Tab', desc = 'Matriz de rigidez [K] = bmatrix n×n (pregunta n en el trigger: Kmat4)' },
  { trigger = 'Tmat', ctx = 'Tab', desc = 'Matriz de transformación [T] de barra 2D (c = cos θ, s = sen θ)' },
  { trigger = 'Fvec · uvec', ctx = 'Tab', desc = 'Vector columna {F} de fuerzas / {u} de desplazamientos' },
  { trigger = 'kmat', ctx = 'Tab', desc = 'Ecuación global K·u = F (con \\mathbf)' },
  { trigger = 'kpart', ctx = 'Tab', desc = 'Sistema particionado (grados libres/restringidos)' },
  { trigger = 'tabeng', ctx = 'Tab', desc = 'Tabla editorial booktabs centrada con caption y label' },
  { trigger = 'figeng', ctx = 'Tab', desc = 'Figura 0.85\\textwidth en Figuras/… lista para Alt+f' },
  { trigger = 'pdv · dv', ctx = 'Tab', desc = 'Derivada parcial / ordinaria \\frac{\\partial a}{\\partial b}' },
  { trigger = 'eqs', ctx = 'Tab', desc = 'Entorno align numerado (equilibrio, compatibilidad)' },
  { trigger = 'verif', ctx = 'Tab', desc = 'Verificación estructural: ratio D/C ≤ 1.00 con veredicto' },
}

-- ------------------------------------------------------------
-- Formato de teclas legible
-- ------------------------------------------------------------

local key_names = {
  Up = '↑', Down = '↓', Left = '←', Right = '→',
  Esc = 'Esc', CR = 'Enter', Tab = 'Tab', Space = 'Espacio',
}

function M.pretty(lhs)
  local out = lhs:gsub('<leader>', 'Espacio ')
  out = out:gsub('<([^<>]+)>', function(inner)
    if not inner:find('-', 1, true) and key_names[inner] then return key_names[inner] end
    local parts = vim.split(inner, '-', { plain = true })
    if #parts == 1 then return '<' .. inner .. '>' end
    local key = parts[#parts]
    local mods = {}
    for i = 1, #parts - 1 do
      local m = parts[i]
      table.insert(mods, ({ C = 'Ctrl', A = 'Alt', M = 'Alt', S = 'Shift' })[m] or m)
    end
    return table.concat(mods, '+') .. '+' .. (key_names[key] or key)
  end)
  return out
end

local mode_names = { n = 'N', i = 'I', x = 'V', v = 'V' }

local function modes_of(map)
  local list = type(map.mode) == 'table' and map.mode or { map.mode }
  local out = {}
  for _, m in ipairs(list) do table.insert(out, mode_names[m] or m) end
  return table.concat(out, ',')
end

-- Agrupa las entradas por categoría y fusiona las que solo difieren en modo
-- (p. ej. Alt+f en normal e inserción) para una hoja compacta.
local function grouped()
  local by_group, order = {}, {}
  for _, g in ipairs(keymaps.groups) do
    by_group[g.id] = {}
    table.insert(order, g)
  end
  local seen = {}
  for _, map in ipairs(keymaps.spec) do
    local key = map.group .. '\0' .. map.lhs
    local entry = seen[key]
    if entry then
      local m = modes_of(map)
      if not entry.modes:find(m, 1, true) then entry.modes = entry.modes .. ',' .. m end
    else
      entry = { keys = M.pretty(map.lhs), modes = modes_of(map), desc = map.desc }
      seen[key] = entry
      table.insert(by_group[map.group], entry)
    end
  end
  return order, by_group
end

-- ------------------------------------------------------------
-- Ventana flotante
-- ------------------------------------------------------------

local function build_lines(width)
  local lines, hls = {}, {}
  local function add(text, hl)
    table.insert(lines, text)
    if hl then table.insert(hls, { #lines - 1, hl }) end
  end

  add('  LALEX · Hoja de atajos  (<leader> = Espacio · N normal · I inserción · V visual)', 'Title')
  add('  ' .. string.rep('─', width - 4), 'FloatBorder')

  local order, by_group = grouped()
  for _, g in ipairs(order) do
    local entries = by_group[g.id]
    if #entries > 0 then
      add('')
      add('  ' .. vim.fn.toupper(g.title), 'Function') -- toupper: también á, é, ñ…
      for _, e in ipairs(entries) do
        local keys = e.keys
        local pad = math.max(1, 26 - vim.fn.strdisplaywidth(keys))
        add(string.format('    %s%s%-6s %s', keys, string.rep(' ', pad), e.modes, e.desc))
      end
    end
  end

  add('')
  add('  SNIPPETS DE INGENIERÍA ESTRUCTURAL (UltiSnips, archivos .tex)', 'Function')
  for _, s in ipairs(M.snippets) do
    local pad = math.max(1, 26 - vim.fn.strdisplaywidth(s.trigger))
    add(string.format('    %s%s%-6s %s', s.trigger, string.rep(' ', pad), s.ctx, s.desc))
  end
  add('')
  add('  q / Esc cerrar  ·  / buscar  ·  docs/ATAJOS.md versión completa', 'Comment')
  return lines, hls
end

function M.open()
  local width = math.min(110, math.max(60, vim.o.columns - 8))
  local lines, hls = build_lines(width)
  local height = math.min(#lines, vim.o.lines - 6)

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].filetype = 'lalexhelp'

  local ns = vim.api.nvim_create_namespace('lalex_help')
  for _, h in ipairs(hls) do
    vim.hl.range(buf, ns, h[2], { h[1], 0 }, { h[1], -1 })
  end

  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    style = 'minimal',
    border = 'rounded',
    title = ' LALEX ',
    title_pos = 'center',
  })
  vim.wo[win].cursorline = true
  vim.wo[win].wrap = false
  vim.wo[win].winhighlight = 'NormalFloat:NormalFloat,FloatBorder:FloatBorder'

  local function close()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end
  for _, lhs in ipairs({ 'q', '<Esc>' }) do
    vim.keymap.set('n', lhs, close, { buffer = buf, nowait = true, silent = true, desc = 'Cerrar ayuda LALEX' })
  end
  vim.api.nvim_create_autocmd('WinLeave', { buffer = buf, once = true, callback = close })
end

-- ------------------------------------------------------------
-- Markdown (docs/ATAJOS.md)
-- ------------------------------------------------------------

local function md_escape(s)
  return (s:gsub('|', '\\|'))
end

function M.markdown()
  local out = {}
  local order, by_group = grouped()
  for _, g in ipairs(order) do
    local entries = by_group[g.id]
    if #entries > 0 then
      table.insert(out, '### ' .. g.title)
      table.insert(out, '')
      table.insert(out, '| Atajo | Modo | Acción |')
      table.insert(out, '|---|---|---|')
      for _, e in ipairs(entries) do
        table.insert(out, string.format('| `%s` | %s | %s |', e.keys, e.modes, md_escape(e.desc)))
      end
      table.insert(out, '')
    end
  end
  return table.concat(out, '\n')
end

vim.api.nvim_create_user_command('LalexHelp', M.open, { desc = 'LALEX: hoja de atajos', force = true })

return M
