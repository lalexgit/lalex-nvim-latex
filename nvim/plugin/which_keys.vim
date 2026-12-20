" ============================================================
" LALEX · vim-which-key
" Las descripciones de <leader> se generan desde lua/lalex/keymaps.lua
" (fuente única de los atajos). 'timeoutlen' se fija en lua/settings.lua.
" ============================================================
let g:mapleader = "\<Space>"
nnoremap <silent> <leader>      :<c-u>WhichKey '<Space>'<CR>
nnoremap <silent> <localleader> :<c-u>WhichKey  '<Space>'<CR>

" Define a separator
let g:which_key_sep = '→'

" Not a fan of floating windows for this
let g:which_key_use_floating_win = 0

" Change the colors if you want
highlight default link WhichKey          Operator
highlight default link WhichKeySeperator DiffAdded
highlight default link WhichKeyGroup     Identifier
highlight default link WhichKeyDesc      Function

" Hide status line
autocmd! FileType which_key
autocmd  FileType which_key set laststatus=0 noshowmode noruler
  \| autocmd BufLeave <buffer> set laststatus=2 noshowmode ruler

" Atajos reales de <leader> (solo descripción: ejecuta el mapeo definido en Lua)
let g:which_key_map = luaeval('require("lalex.keymaps").which_key_map()')

" Acciones propias de which-key (no son mapeos; se ejecutan desde el menú)
let g:which_key_map['e'] = [ ':NvimTreeToggle'       , 'explorador' ]
let g:which_key_map['h'] = [ '<C-W>s'                , 'split abajo' ]
let g:which_key_map['v'] = [ '<C-W>v'                , 'split derecha' ]
let g:which_key_map['T'] = [ ':Rg'                   , 'buscar texto (Rg)' ]

let g:which_key_map.t = {
      \ 'name' : '+terminal' ,
      \ ';' : [':FloatermNew --wintype=popup --height=6'        , 'terminal'],
      \ 'g' : [':FloatermNew lazygit'                           , 'git'],
      \ 'p' : [':FloatermNew python'                            , 'python'],
      \ 't' : [':FloatermToggle'                                , 'toggle'],
      \ }
let g:which_key_map.b = {
      \ 'name'  :   '+buffers',
      \ 'n'    :[':tabnew'                , 'nueva pestaña'],
      \ 'b'    :[':Telescope buffers'     , 'buffers'],
      \ 'c'    :[':BufferClose'           , 'cerrar buffer'],
      \ '1'    :[':BufferGoto 1'          , 'buffer 1'],
      \ '2'    :[':BufferGoto 2'          , 'buffer 2'],
      \ '3'    :[':BufferGoto 3'          , 'buffer 3'],
      \ '4'    :[':BufferGoto 4'          , 'buffer 4'],
      \ '5'    :[':BufferGoto 5'          , 'buffer 5'],
      \ '6'    :[':BufferGoto 6'          , 'buffer 6'],
      \ '7'    :[':BufferGoto 7'          , 'buffer 7'],
      \ '8'    :[':BufferGoto 8'          , 'buffer 8'],
      \ '9'    :[':BufferGoto 9'          , 'buffer 9'],
      \ }

" Register which key map
call which_key#register('<Space>', "g:which_key_map")

" Floaterm: las teclas F1–F4 se definen en lua/floaterm.lua
let g:floaterm_gitcommit='floaterm'
let g:floaterm_autoinsert=1
let g:floaterm_width=0.8
let g:floaterm_height=0.8
let g:floaterm_wintitle=0
let g:floaterm_autoclose=1
