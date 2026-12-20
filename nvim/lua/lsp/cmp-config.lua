vim.g.completeopt="menu,menuone,noselect,noinsert"

-- Setup nvim-cmp.
local cmp = require'cmp'
-- local lspkind = require('lspkind')

local t = function(str)
    return vim.api.nvim_replace_termcodes(str, true, true, true)
end
local kind_icons = {
      Text = "󰉿",
      Method = "󰆧",
      Function = "󰊕",
      Constructor = "",
      Field = "󰜢",
      Variable = "󰀫",
      Class = "󰠱",
      Interface = "",
      Module = "",
      Property = "󰜢",
      Unit = "󰑭",
      Value = "󰎠",
      Enum = "",
      Keyword = "󰌋",
      Snippet = "",
      Color = "󰏘",
      File = "󰈙",
      Reference = "󰈇",
      Folder = "󰉋",
      EnumMember = "",
      Constant = "󰏿",
      Struct = "󰙅",
      Event = "",
      Operator = "󰆕",
      TypeParameter = "",
}
vim.cmd([[
highlight! CmpItemAbbrDeprecated guibg=NONE gui=strikethrough guifg=#808080
highlight! CmpItemAbbrMatch guibg=NONE guifg=#569CD6
highlight! CmpItemAbbrMatchFuzzy guibg=NONE guifg=#569CD6
highlight! CmpItemKindVariable guibg=NONE guifg=#9CDCFE
highlight! CmpItemKindInterface guibg=NONE guifg=#9CDCFE
highlight! CmpItemKindText guibg=NONE guifg=#9CDCFE
highlight! CmpItemKindFunction guibg=NONE guifg=#C586C0
highlight! CmpItemKindMethod guibg=NONE guifg=#C586C0
highlight! CmpItemKindKeyword guibg=NONE guifg=#D4D4D4
highlight! CmpItemKindProperty guibg=NONE guifg=#D4D4D4
highlight! CmpItemKindUnit guibg=NONE guifg=#D4D4D4
]])

--[[ local has_words_before = function()
  local line, col = unpack(vim.api.nvim_win_get_cursor(0))
  return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
end

local feedkey = function(key, mode)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(key, true, true, true), mode, true)
end ]]


cmp.setup({
  snippet = {
    -- REQUIRED - you must specify a snippet engine
    expand = function(args)
      -- vim.fn["vsnip#anonymous"](args.body) -- For `vsnip` users.
      -- require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
      -- require('snippy').expand_snippet(args.body) -- For `snippy` users.
      vim.fn["UltiSnips#Anon"](args.body) -- For `ultisnips` users.
    end,
  },
  mapping = {
    --------ultisnips
    ["<Tab>"] = cmp.mapping({
            c = function()
                if cmp.visible() then
                    cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
                else
                    cmp.complete()
                end
            end,
            -- i = function(fallback)
            --     -- if cmp.visible() then
            --         -- cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
            --     if vim.fn["UltiSnips#CanJumpForwards"]() == 1 then
            --         vim.api.nvim_feedkeys(t("<Plug>(ultisnips_jump_forward)"), 'm', true)
            --     else
            --         fallback()
            --     end
            -- end,
            -- s = function(fallback)
            --     if vim.fn["UltiSnips#CanJumpForwards"]() == 1 then
            --         vim.api.nvim_feedkeys(t("<Plug>(ultisnips_jump_forward)"), 'm', true)
            --     else
            --         fallback()
            --     end
            -- end
        }),
        ["<S-Tab>"] = cmp.mapping({
            c = function()
                if cmp.visible() then
                    cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
                else
                    cmp.complete()
                end
            end,
            i = function(fallback)
                if cmp.visible() then
                    cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
                elseif vim.fn["UltiSnips#CanJumpBackwards"]() == 1 then
                    return vim.api.nvim_feedkeys( t("<Plug>(ultisnips_jump_backward)"), 'm', true)
                else
                    fallback()
                end
            end,
            s = function(fallback)
                if vim.fn["UltiSnips#CanJumpBackwards"]() == 1 then
                    return vim.api.nvim_feedkeys( t("<Plug>(ultisnips_jump_backward)"), 'm', true)
                else
                    fallback()
                end
            end
        }),
        ['<Down>'] = cmp.mapping(cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }), {'i'}),
        ['<Up>'] = cmp.mapping(cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }), {'i'}),
        ['<C-n>'] = cmp.mapping({
            c = function()
                if cmp.visible() then
                    cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
                else
                    vim.api.nvim_feedkeys(t('<Down>'), 'n', true)
                end
            end,
            i = function(fallback)
                if cmp.visible() then
                    cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
                else
                    fallback()
                end
            end
        }),
        ['<C-p>'] = cmp.mapping({
            c = function()
                if cmp.visible() then
                    cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
                else
                    vim.api.nvim_feedkeys(t('<Up>'), 'n', true)
                end
            end,
            i = function(fallback)
                if cmp.visible() then
                    cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
                else
                    fallback()
                end
            end
        }),
        ['<C-b>'] = cmp.mapping(cmp.mapping.scroll_docs(-4), {'i', 'c'}),
        ['<C-f>'] = cmp.mapping(cmp.mapping.scroll_docs(4), {'i', 'c'}),
        ['<C-Space>'] = cmp.mapping(cmp.mapping.complete(), {'i', 'c'}),
        ['<C-e>'] = cmp.mapping({ i = cmp.mapping.close(), c = cmp.mapping.close() }),
        ['<CR>'] = cmp.mapping({
            i = cmp.mapping.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false }),
            -- En : / ? el menú se abre solo y Tab ya escribe la sugerencia en
            -- la línea: Enter cierra el menú y ejecuta siempre (un solo Enter).
            c = function(fallback)
                if cmp.visible() then cmp.close() end
                fallback()
            end
        }),
  },
  sources = cmp.config.sources({
    { name = 'nvim_lsp' },
    -- { name = 'vsnip' }, -- For vsnip users.
    -- { name = 'luasnip' }, -- For luasnip users.
    { name = 'ultisnips' }, -- For ultisnips users.
    -- { name = 'snippy' }, -- For snippy users.
    -- { nane = 'cmp_tabnine'}
    -- { name = 'buffer' },
    { name = 'copilot' },
    { name = 'nvim_lsp_signature_help' }
  }),
  formatting = {
    format = function(entry, vim_item)
      -- Kind icons
      vim_item.kind = string.format('%s %s', kind_icons[vim_item.kind], vim_item.kind) -- This concatonates the icons with the name of the item kind
      -- Source
      -- vim_item.menu = ({
      --   buffer = "[Buffer]",
      --   nvim_lsp = "[LSP]",
      --   luasnip = "[LuaSnip]",
      --   nvim_lua = "[Lua]",
      --   latex_symbols = "[LaTeX]",
      -- })[entry.source.name]
      return vim_item
    end
  },
  view = {
    entries = "custom",
  }
})

-- ------------------------------------------Set configuration for specific filetype.
cmp.setup.filetype('gitcommit', {
  sources = cmp.config.sources({
    { name = 'cmp_git' }, -- You can specify the `cmp_git` source if you were installed it. 
  }, {
    { name = 'buffer' },
  })
})
-- Use buffer source for `/` (if you enabled `native_menu`, this won't work anymore).
-- -- ------------------------------------------------------------
-- LALEX · completado en vivo en la línea de comandos (cmp-cmdline + noice)
-- ------------------------------------------------------------
-- getcompletion() respeta 'ignorecase'/'smartcase': con smartcase, una
-- mayúscula vuelve sensible a mayúsculas y «:PAckerS» no sugería nada. La
-- fuente `cmdline_ic` envuelve a cmp-cmdline y desactiva smartcase SOLO
-- durante la consulta (síncrona), sin cambiar cómo buscan / ? ni :s.
local ok_cmdline, cmp_cmdline = pcall(require, 'cmp_cmdline')
if ok_cmdline then
  local base = cmp_cmdline.new()
  local ic = setmetatable({}, { __index = base })
  function ic:complete(params, callback)
    local ic0, sc0 = vim.o.ignorecase, vim.o.smartcase
    vim.o.ignorecase, vim.o.smartcase = true, false
    local ok, err = pcall(base.complete, base, params, callback)
    vim.o.ignorecase, vim.o.smartcase = ic0, sc0
    if not ok then error(err) end
  end
  cmp.register_source('cmdline_ic', ic)
end

-- cmp escribe la sugerencia con setcmdline() dentro de su mapeo y noice no
-- se entera hasta la siguiente tecla (la caja seguía mostrando «PAckerSy»
-- con la línea real ya en «PackerSync»). Se reescribe la línea después del
-- mapeo para que la caja flotante muestre lo que se va a ejecutar.
local function refresh_cmdline()
  vim.schedule(function()
    if vim.fn.mode() == 'c' then
      vim.fn.setcmdline(vim.fn.getcmdline(), vim.fn.getcmdpos())
      vim.cmd('redraw')
    end
  end)
end

local function cmdline_select(next)
  return cmp.mapping(function()
    if cmp.visible() then
      if next then
        cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
      else
        cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
      end
    else
      cmp.complete()
    end
    refresh_cmdline()
  end, { 'c' })
end

local cmdline_mapping = cmp.mapping.preset.cmdline({
  ['<Tab>'] = cmdline_select(true),
  ['<S-Tab>'] = cmdline_select(false),
})

-- / y ?: palabras del buffer actual mientras escribes la búsqueda
cmp.setup.cmdline({ '/', '?' }, {
  mapping = cmdline_mapping,
  view = { entries = 'custom' },
  sources = {
    { name = 'buffer' },
  },
})

-- :  órdenes, opciones y rutas (sin distinguir mayúsculas)
cmp.setup.cmdline(':', {
  mapping = cmdline_mapping,
  view = { entries = 'custom' },
  matching = { disallow_symbol_nonprefix_matching = false },
  sources = cmp.config.sources({
    { name = 'path' },
  }, {
    { name = ok_cmdline and 'cmdline_ic' or 'cmdline', option = { ignore_cmds = { 'Man', '!' } } },
  }),
})
----- window 
cmp.setup {
  window = {
    completion = { -- rounded border; thin-style scrollbar
      border = 'rounded',
      scrollbar = '║',
      winhighlight = 'Normal:CmpPmenu,FloatBorder:CmpPmenuBorder,CursorLine:PmenuSel,Search:None'
    },
    documentation = { -- no border; native-style scrollbar
      border = {'╭', '─', '╮', '│', '╯', '─', '╰', '│'},
      scrollbar = '║',
      winhighlight = 'Normal:CmpPmenu,FloatBorder:CmpPmenuBorder,CursorLine:PmenuSel,Search:None'
    },
  },
}
