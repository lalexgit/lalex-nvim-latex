" MAPPINGS
" text bfseries
xmap bf S}<Esc>a\bfseries 
" text itshape
xmap it S}<Esc>a\itshape 


" crear un xmap  que al presionar ans cuando esté seleccionado "a-z+-\;[]^_$" con todo tipo de caracteres reemplace por \answerinline{a-z+-\;[]^_$}
" xmap ans <Esc>`>a}<Esc>`<i\answerinline{<Esc>

" \answerinline{…} se movió a <leader>a (visual) en lua/lalex/keymaps.lua:
" `xmap a` ocupaba el prefijo de los objetos de texto a$, ae, ac… de VimTeX.
