-- Global mappings.

-- See `:help vim.diagnostic.*` for documentation on any of the below functions
-- vim.keymap.set('n', '<space>e', vim.diagnostic.open_float)
-- vim.keymap.set('n', '[d', vim.diagnostic.goto_prev)

-- vim.keymap.set('n', ']d', vim.diagnostic.goto_next)
-- vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist)

-- Use LspAttach autocommand to only map the following keys
-- after the language server attaches to the current buffer
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    -- Enable completion triggered by <c-x><c-o>
    vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

    -- Buffer local mappings.
    -- See `:help vim.lsp.*` for documentation on any of the below functions
    local function opts(desc)
      return { buffer = ev.buf, desc = 'LSP: ' .. desc }
    end
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts('Ir a declaración'))
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts('Ir a definición'))
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts('Documentación flotante'))
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts('Ir a implementación'))
    -- gK (antes <C-k>): <C-k> queda reservado para moverse a la ventana superior
    vim.keymap.set('n', 'gK', vim.lsp.buf.signature_help, opts('Firma de la función'))
    -- vim.keymap.set('n', '<space>wa', vim.lsp.buf.add_workspace_folder, opts)
    -- vim.keymap.set('n', '<space>wr', vim.lsp.buf.remove_workspace_folder, opts)

    -- vim.keymap.set('n', '<space>wl', function()
    --   print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    -- end, opts)
    -- vim.keymap.set('n', '<space>D', vim.lsp.buf.type_definition, opts)
    -- vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, opts)
    -- vim.keymap.set({ 'n', 'v' }, '<space>ca', vim.lsp.buf.code_action, opts)

    vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts('Referencias'))

    -- vim.keymap.set('n', '<space>f', function()
    --   vim.lsp.buf.format { async = true }
    -- end, opts)
  end,
})
vim.keymap.set('n', '<leader>do', function() vim.diagnostic.open_float() end, { silent = true, desc = 'Diagnóstico de la línea' })
vim.keymap.set('n', '<leader>d[', function() vim.diagnostic.jump({ count = -1, float = true }) end, { silent = true, desc = 'Diagnóstico anterior' })
vim.keymap.set('n', '<leader>d]', function() vim.diagnostic.jump({ count = 1, float = true }) end, { silent = true, desc = 'Diagnóstico siguiente' })
-- The following command requires plug-ins "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim", and optionally "kyazdani42/nvim-web-devicons" for icon support
vim.keymap.set('n', '<leader>dd', '<cmd>Telescope diagnostics<CR>', { silent = true, desc = 'Lista de diagnósticos (Telescope)' })
-- If you don't want to use the telescope plug-in but still want to see all the errors/warnings, comment out the telescope line and uncomment this:
-- vim.api.nvim_set_keymap('n', '<leader>dd', '<cmd>lua vim.diagnostic.setloclist()<CR>', { noremap = true, silent = true })



-- nnoremap <silent> gd <cmd>lua vim.lsp.buf.definition()<CR>
-- nnoremap <silent> gD <cmd>lua vim.lsp.buf.declaration()<CR>
-- nnoremap <silent> gr <cmd>lua vim.lsp.buf.references()<CR>
-- nnoremap <silent> gi <cmd>lua vim.lsp.buf.implementation()<CR>
-- nnoremap <silent> K <cmd>lua vim.lsp.buf.hover()<CR>
-- nnoremap <silent> <C-k> <cmd>lua vim.lsp.buf.signature_help()<CR>
-- nnoremap <silent> <C-n> <cmd>lua vim.lsp.diagnostic.goto_prev()<CR>
-- nnoremap <silent> <C-p> <cmd>lua vim.lsp.diagnostic.goto_next()<CR>
