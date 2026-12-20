" Navegación entre buffers
nnoremap <C-Right> :BufferNext<CR>
nnoremap <C-l> :BufferNext<CR>
nnoremap <C-Left> :BufferPrevious<CR>
nnoremap <C-h> :BufferPrevious<CR>

" Mapeo para convertir PDF a imágenes
inoremap <A-g> <Esc>:silent execute '!python -m pdf2img convert ' . shellescape(expand('%:p'))<CR>:w<CR>
nnoremap <A-g> :silent execute '!python -m pdf2img convert ' . shellescape(expand('%:p'))<CR>

" -- Adobe Illustrator (abre existente o crea nueva figura en Figuras\ sin rutas fijas)
function! s:NotifyIllustrator(data, is_err) abort
  let l:msg = trim(join(a:data, "\n"))
  if !empty(l:msg)
    call luaeval("vim.notify(_A[1], _A[2], { title = 'Illustrator' })", [l:msg, a:is_err ? 4 : 2])
  endif
endfunction

function! s:OpenInIllustrator() abort
  let l:script = stdpath('config') . '/scripts/illustrator-figuresLeo.py'
  if !filereadable(l:script)
    call s:NotifyIllustrator(['No se encontró el script: ' . l:script], v:true)
    return
  endif
  call jobstart(['python', l:script, getline('.'), expand('%:p:h')], {
        \ 'stdout_buffered': v:true,
        \ 'stderr_buffered': v:true,
        \ 'on_stdout': {_, data -> s:NotifyIllustrator(data, v:false)},
        \ 'on_stderr': {_, data -> s:NotifyIllustrator(data, v:true)},
        \ })
endfunction

inoremap <silent> <A-f> <Esc>:call <SID>OpenInIllustrator()<CR>:w!<CR>
nnoremap <silent> <A-f> :call <SID>OpenInIllustrator()<CR>:w!<CR>

" -- Indentación LaTeX
inoremap <C-A-l> <Esc>:w<CR>:silent execute '!latexindent -w ' . shellescape(expand('%:p'))<CR>:e<CR>i
nnoremap <C-A-l> :w<CR>:silent execute '!latexindent -w ' . shellescape(expand('%:p'))<CR>:e<CR>

" -- Crear y editar archivos LaTeX
nnoremap <A-c> :silent execute '.!python -m gestor-archivos-latex create ' . shellescape(getline('.')) . ' ' . shellescape(expand('%:p:h'))<CR>:w<CR>
nnoremap <A-e> :silent execute '!python -m gestor-archivos-latex edit ' . shellescape(getline('.')) . ' ' . shellescape(expand('%:p:h'))<CR>:w<CR>

" -- Preámbulo precompilador
nnoremap <A-m> :w<CR>:execute '!python -m gestor-archivos-latex compilepreamble ' . shellescape(expand('%:p'))<CR>