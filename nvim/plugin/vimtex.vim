"------------------------------------USAGE
"OPTIONS
let g:vimtex_enabled = 1
let g:vimtex_compiler_enable = 1
let g:vimtex_compiler_method = 'latexmk'
let g:vimtex_compiler_latexmk = {
         \ 'out_dir' : 'build',
         \}
" let g:vimtex_compiler_latexmk_engines = {
"         \ '_'                : 'hlatex',
"         \ 'pdflatex'       : 'hlatex',
"         \}
"note: no está definido latexmk_engines por que en el arhicov .latexmkrc se
"define $pdf_mode=5; 5 para xelatex, 4 para lualatex y 0 para pdflatex.
let g:vimtex_delim_list = {
        \ 'delim_tex' : {
        \   'name' : [
        \     ['[', ']'],
        \     ['{', '}'],
        \     ['\glq', '\grq'],
        \     ['\glqq', '\grqq'],
        \     ['\flq', '\frq'],
        \     ['\flqq', '\frqq'],
        \    ]
        \  }
        \}
let g:vimtex_imaps_enabled=0
let g:vimtex_include_indicators=['input','include','subfile','includeonly','chapterfile']
let g:vimtex_include_search_enabled=1
let g:vimtex_quickfix_mode=1
let g:vimtex_quickfix_autoclose_after_keystrokes=0
let g:vimtex_quickfix_open_on_warning=0
let g:vimtex_syntax_enabled=1
let g:vimtex_syntax_conceal_disable=0
let g:vimtex_syntax_custom_cmds = [
      \ {'name': 'unit', 'mathmode': 1, 'conceal': 1, 'concealchar': ''},
      \ {'name': 'unit', 'mathmode': 0, 'conceal': 1, 'concealchar': ''},
      \ {'name': 'vect', 'mathmode': 1, 'argstyle': 'boldital', 'conceal': 1},
      \ {'name': 'vec', 'mathmode': 1, 'argstyle': 'boldital', 'conceal': 1},
      \ {'name': 'vv', 'mathmode': 1, 'argstyle': 'boldital', 'conceal': 1},
      \ {'name': 'mat' , 'mathmode': 1, 'argstyle': 'bold', 'conceal': 1},
      \ {'name': 'bm'  , 'mathmode': 1, 'argstyle': 'bold', 'conceal': 1},
      \ {'name': 'pmb' , 'mathmode': 1, 'argstyle': 'bold', 'conceal': 1},
      \ {'name': 'textbf', 'mathmode': 0, 'argstyle': 'bold', 'conceal': 1},
      \ {'name': 'keyw', 'mathmode': 0, 'argstyle': 'boldital' , 'conceal': 1},
      \ {'name': 'Prob'    , 'mathmode': 1, 'concealchar': 'ℙ'},
      \ {'name': 'ce'    , 'mathmode': 1, 'concealchar': ''},
      \ {'name': 'ce'    , 'mathmode': 0, 'concealchar': ''},
      \ {'name': 'limits'  , 'mathmode': 1, 'concealchar': ''},
      \ {'name': 'Expect'  , 'mathmode': 1, 'concealchar': '𝔼'},
      \ {'name': 'Var'     , 'mathmode': 1, 'concealchar': '𝕍'},
      \ {'name': 'pdf'     , 'mathmode': 1, 'concealchar': '𝕡'},
      \ {'name': 'qdf'     , 'mathmode': 1, 'concealchar': '𝕢'},
      \ {'name': 'NormDist', 'mathmode': 1, 'concealchar': '𝒩'},
      \ {'name': 'Reals'   , 'mathmode': 1, 'concealchar': 'ℝ'},
      \ {'name': 'Imags'   , 'mathmode': 1, 'concealchar': '𝕀'},
      \ {'name': 'Naturals', 'mathmode': 1, 'concealchar': 'ℕ'},
      \ {'name': 'Integers', 'mathmode': 1, 'concealchar': 'ℤ'},
      \ {'name': 'ones'    , 'mathmode': 1, 'concealchar': '𝟙'},
      \ {'name': 'bigO'    , 'mathmode': 1, 'concealchar': '𝒪'},
      \]
let g:vimtex_syntax_custom_cmds_with_concealed_delims = [
      \ {'name': 'binom',
      \  'nargs': 2,
      \  'mathmode': 1,
      \  'cchar_open': '(',
      \  'cchar_mid': '|',
      \  'cchar_close': ')'},
      \]
let g:vimtex_fold_enabled=1
let g:vimtex_toc_enabled=1
let g:vimtex_mappings_enabled=1
let g:vimtex_indent_enabled=1
"------------------------------------COMPLETION
"------------------------------------FOLDING
"------------------------------------IDENTATION
"------------------------------------SYNTAX HIGHLIGHTING
"SYNTAX CONCEAL
let g:tex_superscripts= "[0-9a-zA-W.,:;+-<>/()=]"
let g:tex_subscripts= "[0-9aehijklmnoprstuvx,+-/().]"
let g:tex_conceal_frac=1
set conceallevel=2
let g:tex_conceal="abdgm"
hi Conceal guifg=white
"SYNTAC CORE ESPECIFICATION
"------------------------------------NAVIGATION
"INCLUDE EXPRESSION
"TABLE OF CONTENTS
"FZF INTEGRATION
" (retirado: vimtex#fzf#run requiere fzf.vim, no instalado; ocultaba el \lt nativo)
" Índice (<leader>lt / \lt): secciones + etiquetas de figuras y tablas
let g:vimtex_toc_config = {
      \ 'split_pos': 'vert leftabove',
      \ 'split_width': 42,
      \ 'show_help': 0,
      \ 'indent_levels': 1,
      \ 'layer_status': {'content': 1, 'label': 1, 'todo': 1, 'include': 0},
      \}
"------------------------------------COMPILATION
"------------------------------------SYNTAX CHECKING
"------------------------------------GRAMMAR CHECKING
"------------------------------------VIEW
"VIEWER CONFIGURATION
" if has('win32')
"   " let g:vimtex_view_general_viewer='okular'
"   " let g:vimtex_view_general_options = '--unique file:@pdf\#src:@line@tex'
" else
"   let g:xwindow_id = system('xdotool getactivewindow') 
"   " let g:vimtex_view_method = 'SumatraPDF.exe'
"   " function! ZathuraHook() dict abort
"   " if self.xwin_id <= 0 | return | endif
"   " silent call system('xdotool windowactivate ' . self.xwin_id . ' --sync')
"   " silent call system('xdotool windowraise ' . self.xwin_id)
"   " endfunction
"   " let g:vimtex_view_zathura_hook_view = 'MyHook'
"   " let g:vimtex_view_zathura_hook_callback = 'MyHook'
"   " function! MyHook()
"   "   silent call system('xdotool windowactivate ' . g:xwindow_id . ' --sync')
"   " endfunction
" endif
"
if has('win32') || (has('unix') && exists('$WSLENV'))
  let g:vimtex_view_general_viewer = 'SumatraPDF.exe'
  let g:vimtex_view_general_options = '-reuse-instance -forward-search @tex @line @pdf'
else
  " let g:vimtex_view_general_viewer = 'zathura'
  " let g:vimtex_view_general_viewer = 'SumatraPDF.exe'
  " let g:vimtex_view_general_options
  "   \ = '-reuse-instance -forward-search @tex @line @pdf'
endif

"------------------------------------DOCUMENTATION
"------------------------------------CONTEXT MENU
"------------------------------------API
let g:vimtex_syntax_custom_envs = [
          \ {
          \   'name': 'empheq',
          \   'math': v:true
          \ },
          \ {
          \   'name': 'answer',
          \   'math': v:true
          \ },
          \ {
          \   'name': 'formula',
          \   'math': v:true
          \ },
          \ {
          \   'name': 'python_code',
          \   'region': 'texPythonCodeZone',
          \   'nested': 'python',
          \ },
          \ {
          \   'name': 'codetexcommentlong',
          \   'region': 'texCodeZone',
          \   'nested': {
          \     'python': 'language=python',
          \     'c': 'language=C',
          \     'rust': 'language=rust',
          \   },
          \ },
          \]
let g:vimtex_syntax_nested = {
          \ 'aliases' : {
          \   'C' : 'c',
          \   'csharp' : 'cs',
          \ },
          \ 'ignored' : {
          \   'sh' : ['shSpecial'],
          \   'bash' : ['shSpecial'],
          \   'cs' : [
          \     'csBraces',
          \   ],
          \   'python' : [
          \     'pythonEscape',
          \     'pythonBEscape',
          \     'pythonBytesEscape',
          \   ],
          \   'java' : [
          \     'javaError',
          \   ],
          \   'haskell' : [
          \     'hsVarSym',
          \   ],
          \ }
          \}
let g:vimtex_syntax_packages = {
          \ 'amsmath': {'conceal': 1, 'load': 2},
          \ 'babel': {'conceal': 1},
          \ 'hyperref': {'conceal': 1},
          \ 'fontawesome5': {'conceal': 1},
          \}

autocmd User VimtexEventViewReverse normal! zOzz

" ------------------------------------------------------------------
" Windows: detener latexmk con todo su árbol y limpiar huérfanos
" ------------------------------------------------------------------
" jobstop() solo mata el cmd.exe que lanzó Neovim; el latexmk -pvc de
" dentro seguía vivo, sin salida, y en cada guardado LuaTeX fallaba con
" «fflush() failed (Invalid argument)» y pisaba build\*.log.
if has('win32')
  let s:lalex_huerfanos_ps1 = expand('<sfile>:p:h:h') . '\scripts\latexmk-huerfanos.ps1'

  function! s:lalex_kill_tree() abort dict
    try
      let l:pid = jobpid(self.job)
    catch
      let l:pid = 0
    endtry
    if l:pid > 0
      call system(['taskkill', '/PID', string(l:pid), '/T', '/F'])
    endif
    call jobstop(self.job)
  endfunction

  " Cierra los latexmk huérfanos del documento y devuelve
  " {'cerrados': [pid, ...], 'otros': [[pid latexmk, pid nvim], ...]}
  function! s:lalex_revisar_latexmk(compiler) abort
    let l:res = {'cerrados': [], 'otros': []}
    if system(['tasklist', '/FI', 'IMAGENAME eq latexmk.exe', '/NH']) !~? 'latexmk'
      return l:res
    endif
    let l:nombre = fnamemodify(get(a:compiler.file_info, 'target', b:vimtex.tex), ':t')
    for l:linea in systemlist(['powershell', '-NoProfile', '-NonInteractive',
          \ '-ExecutionPolicy', 'Bypass', '-File', s:lalex_huerfanos_ps1,
          \ '-Nombre', l:nombre, '-NvimPropio', string(getpid())])
      let l:campos = split(trim(l:linea))
      if len(l:campos) == 2 && l:campos[0] ==# 'huerfano'
        call add(l:res.cerrados, l:campos[1])
      elseif len(l:campos) == 3 && l:campos[0] ==# 'otro'
        call add(l:res.otros, l:campos[1:])
      endif
    endfor
    if !empty(l:res.cerrados)
      call vimtex#log#info('Cerrados latexmk huérfanos de ' . l:nombre . ': '
            \ . join(l:res.cerrados, ', '))
    endif
    return l:res
  endfunction

  " Ruta de un archivo de salida del documento (build\<nombre>.<ext>)
  function! s:lalex_salida(compiler, ext) abort
    let l:dir = empty(a:compiler.out_dir) ? '.' : a:compiler.out_dir
    if l:dir !~# '^\a:[\\/]\|^[\\/]'
      let l:dir = a:compiler.file_info.root . '/' . l:dir
    endif
    return l:dir . '/' . a:compiler.file_info.target_name . '.' . a:ext
  endfunction

  function! s:lalex_restaurar_silencio(previo, ...) abort
    let g:vimtex_compiler_silent = a:previo
  endfunction

  function! s:lalex_start(...) abort dict
    let l:revision = s:lalex_revisar_latexmk(self)
    let l:cerrados = l:revision.cerrados
    " Dos compilaciones del mismo documento se pisan build\*.aux, .bcf y
    " .pdf y se relanzan una a otra sin fin: no se inicia una segunda.
    if !empty(l:revision.otros) && !get(g:, 'lalex_permitir_compilacion_doble', 0)
      let l:pids = map(copy(l:revision.otros), {_, v -> v[1]})
      call vimtex#log#warning(
            \ 'Otro Neovim abierto (PID ' . join(l:pids, ', ') . ') ya compila '
            \ . fnamemodify(get(self.file_info, 'target', b:vimtex.tex), ':t') . '.',
            \ 'No se inicia una segunda compilación: se pisarían los archivos de build.',
            \ 'Cierra ese Neovim con :q o detén allí la compilación (Espacio lc).')
      " VimTeX anunciaría «Compiler started» al volver: se silencia esta vez
      let l:previo = get(g:, 'vimtex_compiler_silent', 0)
      let g:vimtex_compiler_silent = 1
      call timer_start(0, function('s:lalex_restaurar_silencio', [l:previo]))
      return
    endif
    " Si la última pasada terminó en error fatal (p. ej. la de un huérfano),
    " latexmk la daría por buena al no haber cambios en el .tex: se borra su
    " registro para que recompile desde cero.
    let l:log = s:lalex_salida(self, 'log')
    if !empty(l:cerrados) || (filereadable(l:log)
          \ && match(readfile(l:log, '', -5), 'Fatal error occurred') >= 0)
      call delete(s:lalex_salida(self, 'fdb_latexmk'))
    endif
    return call(self._lalex_start, a:000, self)
  endfunction

  function! s:lalex_parchear_compilador() abort
    let l:c = get(get(b:, 'vimtex', {}), 'compiler', {})
    if empty(l:c) || has_key(l:c, '_lalex_start') || !has_key(l:c, 'start')
      return
    endif
    let l:c._lalex_start = l:c.start
    let l:c.start = function('s:lalex_start')
    if has('nvim')
      let l:c.kill = function('s:lalex_kill_tree')
    endif
  endfunction

  augroup lalex_vimtex_windows
    autocmd!
    autocmd User VimtexEventInitPost call s:lalex_parchear_compilador()
  augroup END
endif
