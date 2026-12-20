require('nvim-treesitter.install').ts_generate_args = { 'generate' }
-- Paréntesis arcoíris: rainbow-delimiters.nvim (sucesor de nvim-ts-rainbow2,
-- que es incompatible con Neovim 0.13). Se configura con vim.g.rainbow_delimiters
-- en lua/indentline.lua; no es un módulo de nvim-treesitter.


require'nvim-treesitter.configs'.setup{
  ensure_installed = {"python","lua","latex","html", "css"},
  sync_install = false,
  auto_install=true,
  incremental_selection = {
    enable = true,
  },
  highlight = {
    enable = true,
    additional_vim_regex_highlighting = true,
  },
  indent = { enable = true, disable = {"yaml"}},
  autotag={
    enable = false,
  },
  playground = {
    enable = true,
    disable = {},
    updatetime = 25, -- Debounced time for highlighting nodes in the playground from source code
    persist_queries = false, -- Whether the query persists across vim sessions
    keybindings = {
      toggle_query_editor = 'o',
      toggle_hl_groups = 'i',
      toggle_injected_languages = 't',
      toggle_anonymous_nodes = 'a',
      toggle_language_display = 'I',
      focus_language = 'f',
      unfocus_language = 'F',
      update = 'R',
      goto_node = '<cr>',
      show_help = '?',
    },
  }
}
