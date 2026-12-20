" ============================================================
" LALEX · vim-which-key
" Las descripciones de <leader> se generan desde lua/lalex/keymaps.lua
" (fuente única de los atajos). 'timeoutlen' se fija en lua/settings.lua.
" ============================================================
let g:mapleader = "\<Space>"
" Antes de abrir el menú se regenera g:which_key_map con los mapeos visibles
" en el buffer actual (incluidos los buffer-local de .tex y LSP).
" El nombre contiene 'WhichKey' para que vim-which-key no lo liste.
function! LalexWhichKey() abort
  call s:lalex_which_key_map()
  WhichKey '<Space>'
endfunction
nnoremap <silent> <leader>      :<c-u>call LalexWhichKey()<CR>
nnoremap <silent> <localleader> :<c-u>call LalexWhichKey()<CR>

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

" IMPORTANTE: vim-which-key usa la `desc` de un mapeo como si fuera la orden
" y la teclea en el buffer. Nunca registrar aquí descripciones sueltas
" ('lc' : 'Compilar…'): cada entrada debe ser [orden, descripción].
" Los atajos reales de <leader> llegan desde lua/lalex/keymaps.lua como
" [':LalexKey lc', 'Compilar…'], que ejecuta el mapeo real con maparg().

" Acciones propias de which-key (no son mapeos; se ejecutan desde el menú)
let s:which_key_extra = {}
let s:which_key_extra['e'] = [ ':NvimTreeToggle'       , 'explorador' ]
let s:which_key_extra['h'] = [ '<C-W>s'                , 'split abajo' ]
let s:which_key_extra['v'] = [ '<C-W>v'                , 'split derecha' ]
let s:which_key_extra['T'] = [ ':Rg'                   , 'buscar texto (Rg)' ]

let s:which_key_extra.t = {
      \ 'name' : '+terminal' ,
      \ ';' : [':FloatermNew --wintype=popup --height=6'        , 'terminal'],
      \ 'g' : [':FloatermNew lazygit'                           , 'git'],
      \ 'p' : [':FloatermNew python'                            , 'python'],
      \ 't' : [':FloatermToggle'                                , 'toggle'],
      \ }
let s:which_key_extra.b = {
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

function! s:lalex_which_key_map() abort
  let g:which_key_map = luaeval('require("lalex.keymaps").which_key_map()')
  call extend(g:which_key_map, deepcopy(s:which_key_extra), 'force')
endfunction
call s:lalex_which_key_map()

" Register which key map (el nombre se evalúa cada vez que se abre el menú)
call which_key#register('<Space>', "g:which_key_map")

" Floaterm: las teclas F1–F4 se definen en lua/floaterm.lua
let g:floaterm_gitcommit='floaterm'
let g:floaterm_autoinsert=1
let g:floaterm_width=0.8
let g:floaterm_height=0.8
let g:floaterm_wintitle=0
let g:floaterm_autoclose=1
