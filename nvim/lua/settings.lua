-- Fold Stuff
vim.wo.foldenable = true
vim.wo.foldnestmax = 1000
vim.wo.foldmethod = 'syntax'

-- Work with several buffers
vim.o.hidden = true

-- Nice Time (CursorHold/diagnósticos/gitsigns sin saturar la CPU)
vim.o.updatetime = 250

-- Espera de combinaciones de teclas (<leader>, which-key)
vim.o.timeoutlen = 350
vim.o.ttimeoutlen = 10

-- Tabs to Spaces
vim.o.expandtab = true
vim.bo.expandtab = true

-- Correct level of indentation
vim.o.shiftwidth = 2
vim.bo.shiftwidth = 2

-- I have a special configuration for each file in ftplugin/
vim.o.softtabstop = 2
vim.bo.softtabstop = 2

-- Autoident
vim.o.autoindent = true
vim.bo.autoindent = true
vim.cmd([[
  set breakindent
]])

-- vim.o.smartindent = true
-- vim.bo.smartindent = true

-- Highlight all matches while searching

-- Ignorecase in search pattern
vim.o.ignorecase = true

-- Override the 'ignorecase' option if the search pattern contains upper case characters
vim.o.smartcase = true

-- Swapfiles are nice
vim.o.swapfile = true

-- Swapfile config
vim.o.shortmess = vim.o.shortmess .. 'c'
vim.o.directory = vim.fn.expand(vim.fn.stdpath('data') .. '/swap//')

-- Backups are nice
vim.o.backup = true

-- Backup config
vim.o.backupcopy = 'yes'
vim.o.backupdir = vim.fn.expand(vim.fn.stdpath('data') .. '/backup//')

-- Undofiles are truly nice!
vim.o.undofile = true
vim.o.undodir = vim.fn.expand(vim.fn.stdpath('data') .. '/undo//')

-- Shows the effects of a command incrementally, as you type
vim.o.inccommand = 'split'

-- WildIgnore Stuff
local wildignored = {
  'tags',
  '*/__pycache__/*',
  'build/*',
  'build.?/*',
  '*/node_modules/*',
  '*/env/*',
  '*.png',
  '*.jpg',
  '*.jpeg',
  '*/migrations/*',
  '*/.git/*',
}

-- local wildignore = ''
-- for i = 1, #wildignored do
--   wildignore = wildignore .. wildignored[i] .. ','
-- end

-- -- Finally, set wildignore...
-- vim.o.wildignore = wildignore

-- Suffixes Stuff
-- Get a lower priority when multiple files match a wildcard
-- local suffixesed = {
--   '.aux',
--   '.log',
--   '.dvi',
--   '.bbl',
--   '.blg',
--   '.brf',
--   '.cb',
--   '.ind',
--   '.idx',
--   '.ilg',
--   '.inx',
--   '.out',
--   '.toc',
--   '.o',
--   '.obj',
--   '.dll',
--   '.class',
--   '.pyc',
--   '.ipynb',
--   '.so',
--   '.swp',
--   '.zip',
--   '.exe',
--   '.jar',
--   '.gz',
-- }

-- local suffixes = ''
-- for i = 1, #suffixesed do
--   suffixes = suffixes .. suffixesed[i] .. ','
-- end

-- -- Finally, set suffixesed...
-- vim.o.suffixes = suffixes

--  When set case is ignored when completing file names and directories
-- vim.o.wildignorecase = true
-- vim.o.wildcharm = 26

-- Enables "enhanced mode" of command-line completion... that its <Tab> completion
-- vim.o.wildmenu = true
-- vim.o.wildmode = 'longest:full,full'

-- Minimal number of screen lines to keep above and below the cursor
vim.o.scrolloff = 6
vim.o.sidescrolloff = 4

-- RipGrep needed
vim.o.grepprg = 'rg --vimgrep --no-heading --hidden --smart-case --no-ignore-vcs'
vim.o.grepformat = '%f:%l:%c:%m,%f:%l:%m'

-- Important
vim.o.completeopt = 'menuone,noinsert,noselect'

-- Very lazy please
-- vim.o.lazyredraw = true

-- Error Format
vim.o.errorformat = vim.o.errorformat .. ',%f'

-- Necesary
vim.cmd('filetype plugin indent on')

-- Visually select and copy without line numbers
-- vim.o.mouse = 'a'
vim.cmd('set mouse+=a')
-- trigger `autoread` when files changes on disk
vim.o.autoread = true
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold', 'CursorHoldI' }, {
  group = vim.api.nvim_create_augroup('LalexAutoread', { clear = true }),
  callback = function()
    if vim.fn.mode() ~= 'c' and vim.fn.getcmdwintype() == '' then
      vim.cmd('silent! checktime')
    end
  end,
})

-- Don't redraw while executing macros
vim.o.ttyfast = true

-- File Format
vim.o.ff = 'unix'

-- Bigger history
vim.g.history = 1000

-- Add chars to '%'
vim.bo.matchpairs = "(:),{:},[:],<:>,':',$:$"

-- ============================================================
-- LALEX v2 · Interfaz sobria de ingeniería
-- ============================================================

-- Números híbridos y referencia visual de la línea actual
vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.cursorlineopt = 'number,line'
vim.o.signcolumn = 'yes'        -- evita saltos de texto con gitsigns/diagnósticos

-- Párrafos largos: ajuste por palabras, respetando sangría
vim.o.wrap = true
vim.o.linebreak = true
vim.o.breakindent = true
vim.o.breakindentopt = 'shift:2,sbr'
vim.o.showbreak = '↪ '

-- Ventanas y menús
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.pumheight = 12
vim.o.showmode = false          -- el modo lo muestra la statusline

-- Ortografía: español por defecto (se activa con <leader>ls)
vim.o.spelllang = 'es'

-- Conceal LaTeX: activo fuera de la línea del cursor; la línea actual
-- siempre se despliega (concealcursor vacío) para editar sin tropiezos.
vim.o.conceallevel = 2
vim.o.concealcursor = ''

-- Quickfix compacta (errores de VimTeX, grep, diagnósticos)
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('LalexQuickfix', { clear = true }),
  pattern = 'qf',
  callback = function(ev)
    local win = vim.fn.bufwinid(ev.buf)
    if win == -1 then return end
    vim.wo[win].wrap = false
    vim.wo[win].relativenumber = false
    vim.wo[win].cursorline = true
    vim.wo[win].signcolumn = 'no'
    local items = #vim.fn.getqflist()
    vim.api.nvim_win_set_height(win, math.max(3, math.min(items, 8)))
  end,
})

-- Resaltado breve al copiar y pegar (vim.hl.hl_op reemplaza a on_yank en 0.13)
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  group = vim.api.nvim_create_augroup('LalexYank', { clear = true }),
  callback = function()
    vim.hl.hl_op({ timeout = 150 })
  end,
})
