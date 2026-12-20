-- ============================================================
-- LALEX · Servidores LSP (API nativa vim.lsp.config, Neovim 0.11+)
-- nvim-lspconfig aporta solo las definiciones base (directorio lsp/).
-- ============================================================

local capabilities = require('cmp_nvim_lsp').default_capabilities(
  vim.lsp.protocol.make_client_capabilities()
)

-- Capacidades comunes a todos los servidores
vim.lsp.config('*', { capabilities = capabilities })

-- Ajustes propios de TexLab
vim.lsp.config('texlab', require('lsp.texlab'))

-- Servidores deseados. Solo se habilitan los que están instalados:
-- evita errores al abrir archivos y no gasta tiempo en ejecutables ausentes.
local servers = { 'texlab', 'html', 'cssls', 'pyright', 'ts_ls', 'bashls', 'vimls' }
-- 'ltex' (gramática) se puede añadir aquí si se instala ltex-ls.

local enabled = {}
for _, name in ipairs(servers) do
  local cfg = vim.lsp.config[name]
  local cmd = cfg and cfg.cmd
  if type(cmd) == 'table' and cmd[1] and vim.fn.executable(cmd[1]) == 1 then
    table.insert(enabled, name)
  end
end

vim.lsp.enable(enabled)
