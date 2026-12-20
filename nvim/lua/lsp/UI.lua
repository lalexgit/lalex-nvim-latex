-- ------------------------Borders

local border = {
      {"╭", "FloatBorder"},
      {"─", "FloatBorder"},
      {"╮", "FloatBorder"},
      {"│", "FloatBorder"},
      {"╯", "FloatBorder"},
      {"─", "FloatBorder"},
      {"╰", "FloatBorder"},
      {"│", "FloatBorder"},
}

-- LSP settings (for overriding per client)
local handlers =  {
--   ["textDocument/hover"] =  vim.lsp.with(vim.lsp.handlers.hover, {border = border}),
--   ["textDocument/signatureHelp"] =  vim.lsp.with(vim.lsp.handlers.signature_help, {border = border }),
}

-- Do not forget to use the on_attach function
-- require 'lspconfig'.myserver.setup { handlers=handlers }
-- require 'lspconfig'.texlab.setup { handlers=handlers }
-- require 'lspconfig'.pyright.setup { handlers=handlers }

-- To instead override globally
local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview
function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
  opts = opts or {}
  opts.border = opts.border or border
  return orig_util_open_floating_preview(contents, syntax, opts, ...)
end

-- require 'lspconfig'.myservertwo.setup {}
-- require 'lspconfig'.texlab.setup {}
-- require 'lspconfig'.pyright.setup {}


-- -------------------------------Completion kinds
-- local M = {}
-- M.icons = {
--   Class = " ",
--   Color = " ",
--   Constant = " ",
--   Constructor = " ",
--   Enum = " ",
--   EnumMember = " ",
--   Field = " ",
--   File = " ",
--   Folder = " ",
--   Function = " ",
--   Interface = "ﰮ ",
--   Keyword = " ",
--   Method = "ƒ ",
--   Module = " ",
--   Property = " ",
--   Snippet = "﬌ ",
--   Struct = " ",
--   Text = " ",
--   Unit = " ",
--   Value = " ",
--   Variable = " ",
-- }
-- function M.setup()
--   local kinds = vim.lsp.protocol.CompletionItemKind
--   for i, kind in ipairs(kinds) do
--     kinds[i] = M.icons[kind] or kind
--   end
-- end
-- return M

-- ---------------------------------Customizing how diagnostics are displayed
-- (API 0.11+: los signos se definen en vim.diagnostic.config, no con sign_define)
vim.diagnostic.config({
  underline = true,
  update_in_insert = false,       -- no recalcular mientras se escribe (rendimiento)
  severity_sort = true,
  virtual_text = {
    source = true,
    prefix = '󱎸',
  },
  float = {
    source = true,
    border = 'rounded',
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = ' ',
      [vim.diagnostic.severity.WARN]  = ' ',
      [vim.diagnostic.severity.HINT]  = ' ',
      [vim.diagnostic.severity.INFO]  = ' ',
    },
    numhl = {
      [vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
      [vim.diagnostic.severity.WARN]  = 'DiagnosticSignWarn',
      [vim.diagnostic.severity.HINT]  = 'DiagnosticSignHint',
      [vim.diagnostic.severity.INFO]  = 'DiagnosticSignInfo',
    },
  },
})

-- -------------------------------Show line diagnostics automatically in hover window
-- Usa 'updatetime' global (250 ms, ver settings.lua). Grupo propio para no
-- borrar otros autocmds de CursorHold (p. ej. autoread).
vim.api.nvim_create_autocmd('CursorHold', {
  group = vim.api.nvim_create_augroup('LalexDiagnosticFloat', { clear = true }),
  callback = function()
    vim.diagnostic.open_float(nil, { focus = false, scope = 'cursor' })
  end,
})
