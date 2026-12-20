-- ============================================================
-- LALEX · Utilidades LaTeX (VimTeX + SumatraPDF + Illustrator)
-- Funciones usadas por los atajos (lalex.keymaps), el dashboard y la
-- statusline. Sin efectos al cargarse.
-- ============================================================

local M = {}

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = 'LALEX' })
end

local function is_tex(buf)
  local ft = vim.bo[buf or 0].filetype
  return ft == 'tex' or ft == 'plaintex' or ft == 'latex'
end

-- ------------------------------------------------------------
-- Estado para la statusline (llamadas baratas: se evalúan en cada redibujo)
-- ------------------------------------------------------------

-- Estado del compilador VimTeX:
--  -1 sin iniciar · 0 detenido · 1 compilando · 2 éxito · 3 error
local compiler_labels = {
  [0] = '○ TeX',
  [1] = '◐ compilando',
  [2] = '● TeX OK',
  [3] = '✗ TeX error',
}

function M.vimtex_status()
  if not is_tex() then return '' end
  local status = vim.fn.eval([[get(get(get(b:, 'vimtex', {}), 'compiler', {}), 'status', -1)]])
  return compiler_labels[status] or '○ TeX'
end

function M.vimtex_status_color()
  local status = vim.fn.eval([[get(get(get(b:, 'vimtex', {}), 'compiler', {}), 'status', -1)]])
  if status == 1 then return { fg = '#E0AF68' } end
  if status == 2 then return { fg = '#9ECE6A' } end
  if status == 3 then return { fg = '#F7768E', gui = 'bold' } end
  return { fg = '#565F89' }
end

-- Ortografía activa: muestra el idioma (p. ej. "ES")
function M.spell_status()
  if not vim.wo.spell then return '' end
  local langs = {}
  for lang in vim.bo.spelllang:gmatch('[^,]+') do
    table.insert(langs, (lang:match('^(%a%a)') or lang):upper())
  end
  return '󰓆 ' .. table.concat(langs, ',')
end

-- Conceal activo (solo relevante en LaTeX)
function M.conceal_status()
  if not is_tex() or vim.wo.conceallevel == 0 then return '' end
  return '∑ conceal'
end

-- ------------------------------------------------------------
-- Alternadores
-- ------------------------------------------------------------

function M.toggle_conceal()
  if vim.wo.conceallevel > 0 then
    vim.wo.conceallevel = 0
    notify('Conceal desactivado: código LaTeX completo')
  else
    vim.wo.conceallevel = 2
    vim.wo.concealcursor = ''
    notify('Conceal activado (la línea del cursor siempre se despliega)')
  end
end

function M.toggle_spell()
  if vim.wo.spell then
    vim.wo.spell = false
    notify('Ortografía desactivada')
    return
  end
  vim.bo.spelllang = 'es'
  if #vim.api.nvim_get_runtime_file('spell/es.utf-8.spl', false) == 0 then
    notify('No se encontró el diccionario español (es.utf-8.spl).\n'
      .. 'Neovim ofrecerá descargarlo en ' .. vim.fn.stdpath('data') .. '/site/spell',
      vim.log.levels.WARN)
  end
  vim.wo.spell = true
  notify('Ortografía activada: español (]s / [s navegar · z= sugerencias · zg aceptar)')
end

-- ------------------------------------------------------------
-- Inserción estructural
-- ------------------------------------------------------------

local function slug(name)
  name = vim.trim(name or '')
  name = name:gsub('%.%w+$', '')          -- sin extensión: VimTeX/latexmk eligen pdf/png
  name = name:gsub('[%s/\\]+', '-')
  return name
end

-- Inserta un entorno figure apuntando a Figuras/<nombre>, con el cursor en
-- la línea \includegraphics para abrir/crear la figura con Alt+f.
function M.insert_figure()
  vim.ui.input({ prompt = 'Nombre de la figura (Figuras/…): ', default = 'figura' }, function(input)
    local name = slug(input)
    if name == '' then return end
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local indent = vim.fn.getline(row):match('^%s*')
    local lines = {
      '\\begin{figure}[htbp]',
      '  \\centering',
      '  \\includegraphics[width=0.85\\textwidth]{Figuras/' .. name .. '}',
      '  \\caption{}',
      '  \\label{fig:' .. name .. '}',
      '\\end{figure}',
    }
    for i, l in ipairs(lines) do lines[i] = indent .. l end
    vim.api.nvim_buf_set_lines(0, row, row, false, lines)
    vim.api.nvim_win_set_cursor(0, { row + 3, #lines[3] - 1 })
    notify('Figura insertada · Alt+f abre/crea Figuras/' .. name .. ' en Illustrator')
  end)
end

-- ------------------------------------------------------------
-- Búsqueda de etiquetas y encabezados en el proyecto
-- ------------------------------------------------------------

function M.find_labels()
  local ok, builtin = pcall(require, 'telescope.builtin')
  if not ok then
    notify('Telescope no está disponible', vim.log.levels.ERROR)
    return
  end
  builtin.grep_string({
    prompt_title = 'LALEX · \\label y encabezados',
    search = [[\\(label|part|chapter|section|subsection|subsubsection|paragraph)\*?\{]],
    use_regex = true,
    additional_args = function() return { '--glob', '*.tex' } end,
  })
end

-- ------------------------------------------------------------
-- Nuevo documento LaTeX (plantilla rápida)
-- ------------------------------------------------------------

M.template = {
  '% !TEX program = pdflatex',
  '\\documentclass[11pt,a4paper]{article}',
  '',
  '% --- Idioma y tipografía ------------------------------------',
  '\\usepackage[spanish,es-tabla]{babel}',
  '\\usepackage[T1]{fontenc}',
  '\\usepackage{lmodern}',
  '\\usepackage{microtype}',
  '',
  '% --- Matemática e ingeniería ---------------------------------',
  '\\usepackage{amsmath,amssymb,bm}',
  '\\usepackage{siunitx}',
  '',
  '% --- Figuras y tablas ----------------------------------------',
  '\\usepackage{graphicx}',
  '\\usepackage{booktabs}',
  '',
  '% --- Página y enlaces ----------------------------------------',
  '\\usepackage[margin=2.5cm]{geometry}',
  '\\usepackage{hyperref}',
  '',
  '\\title{%s}',
  '\\author{}',
  '\\date{\\today}',
  '',
  '\\begin{document}',
  '\\maketitle',
  '',
  '\\section{Introducción}',
  '',
  '',
  '\\end{document}',
}

function M.new_document()
  vim.ui.input({ prompt = 'Nuevo documento LaTeX: ', default = 'main.tex', completion = 'file' }, function(input)
    if not input or vim.trim(input) == '' then return end
    local path = vim.trim(input)
    if not path:match('%.tex$') then path = path .. '.tex' end
    vim.cmd('edit ' .. vim.fn.fnameescape(path))
    local buf = vim.api.nvim_get_current_buf()
    local empty = vim.api.nvim_buf_line_count(buf) == 1 and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ''
    if not empty then
      notify(path .. ' ya existe: se abrió sin modificar', vim.log.levels.WARN)
      return
    end
    local title = vim.fn.fnamemodify(path, ':t:r')
    local lines = vim.deepcopy(M.template)
    for i, l in ipairs(lines) do
      if l:find('%s', 1, true) then lines[i] = l:format(title) end
    end
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { #lines - 2, 0 })
    notify('Plantilla creada · <leader>w guardar · <leader>lc compilar')
  end)
end

-- ------------------------------------------------------------
-- Adobe Illustrator (Alt+f): abre la figura de la línea actual o crea una
-- nueva en Figuras\ — equivalente exacto del antiguo s:OpenInIllustrator.
-- ------------------------------------------------------------

local function notify_illustrator(data, is_err)
  local msg = vim.trim(table.concat(data or {}, '\n'))
  if msg ~= '' then
    vim.notify(msg, is_err and vim.log.levels.ERROR or vim.log.levels.INFO, { title = 'Illustrator' })
  end
end

function M.open_illustrator()
  local script = vim.fn.stdpath('config') .. '/scripts/illustrator-figuresLeo.py'
  if vim.fn.filereadable(script) == 1 then
    vim.fn.jobstart({ 'python', script, vim.fn.getline('.'), vim.fn.expand('%:p:h'), tostring(vim.fn.col('.')) }, {
      stdout_buffered = true,
      stderr_buffered = true,
      on_stdout = function(_, data) notify_illustrator(data, false) end,
      on_stderr = function(_, data) notify_illustrator(data, true) end,
    })
  else
    notify_illustrator({ 'No se encontró el script: ' .. script }, true)
  end
  vim.cmd('write!')
end

return M
