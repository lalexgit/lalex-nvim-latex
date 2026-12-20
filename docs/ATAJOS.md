# LALEX · Hoja de atajos y snippets

Referencia completa de la configuración de Neovim de LALEX (Neovim 0.13 · Windows · packer.nvim · VimTeX + SumatraPDF + Illustrator).

- **`<leader>` = Espacio.** Si haces una pausa tras pulsarlo, vim-which-key muestra el menú con todas las opciones.
- **Modo:** `N` normal · `I` inserción · `V` visual.
- **Dentro de Neovim:** `:LalexHelp` o `Espacio ?` abre esta misma hoja en una ventana flotante (se cierra con `q` o `Esc`).
- **Fuente única:** todos los atajos se declaran en [`nvim/lua/lalex/keymaps.lua`](../nvim/lua/lalex/keymaps.lua). Las tablas de la sección «Atajos» se generan desde ese archivo; si cambias un atajo, regenera este documento (ver al final).

## Atajos

### Navegación, búsqueda y edición básica

| Atajo | Modo | Acción |
|---|---|---|
| `Ctrl+h · Ctrl+j · Ctrl+k · Ctrl+l` | N | Cambiar de panel: izquierda · abajo · arriba · derecha (p. ej. al quickfix) |
| `:N · NG` | N | Ir a la línea N (:120 o 120G) · gg inicio · G final |
| `/texto · ?texto` | N | Buscar hacia abajo / arriba en la caja flotante (Enter confirma) |
| `n · N · Esc` | N | Coincidencia siguiente · anterior · quitar resaltado |
| `:bp · :bn · Ctrl+6 · :bd` | N | Buffers abiertos: anterior · siguiente · alternar con el último · cerrar |
| `Espacio ff · Espacio fw` | N | Telescope: buscar archivos · buscar texto en el proyecto |
| `i · Esc` | N,I | Entrar en modo inserción · volver a modo normal |
| `dd · u · Ctrl+r` | N | Borrar línea · deshacer · rehacer |
| `:w · Espacio w` | N | Guardar el archivo |
| `:Pac… · Tab · Enter` | N | Línea de comandos con sugerencias en vivo (sin distinguir mayúsculas) |
| `:cclose` | N | Cerrar el panel quickfix de VimTeX (abrirlo: Espacio le) |
| `Espacio lc` | N | Compilar el documento (pulsar otra vez = detener) |

### VimTeX / LaTeX

| Atajo | Modo | Acción |
|---|---|---|
| `Espacio lc` | N | Compilar (latexmk continuo; repetir = detener) |
| `Espacio lv` | N | Ver PDF en SumatraPDF (forward search) |
| `Espacio lt` | N | Índice: capítulos, secciones, figuras y tablas |
| `Espacio le` | N | Errores y avisos de compilación (quickfix) |
| `Espacio lk` | N | Limpiar archivos auxiliares (.aux, .log, …) |
| `Espacio lx` | N | Alternar conceal (símbolos ↔ código LaTeX) |
| `Espacio ls` | N | Alternar ortografía en español (es) |
| `Espacio if` | N | Insertar entorno figure → Figuras/… (listo para Alt+f) |
| `\ll · \lv · \lt …` | N | Atajos nativos de VimTeX (<localleader> = \), intactos |

### Figuras, Illustrator y herramientas externas

| Atajo | Modo | Acción |
|---|---|---|
| `Alt+f` | N,I | Abrir/crear en Illustrator la figura de la línea (Figuras\) y guardar |
| `Ctrl+Alt+l` | N,I | Guardar e indentar con latexindent (en I vuelve a inserción) |
| `Alt+g` | N,I | Convertir PDF a imágenes (pdf2img; en I además guarda) |
| `Alt+c` | N | Crear archivo LaTeX desde la línea (gestor-archivos-latex) |
| `Alt+e` | N | Editar archivo LaTeX de la línea (gestor-archivos-latex) |
| `Alt+m` | N | Precompilar el preámbulo (gestor-archivos-latex) |

### Navegación y búsqueda (Telescope)

| Atajo | Modo | Acción |
|---|---|---|
| `Espacio ff` | N | Buscar archivos |
| `Espacio fw` | N | Buscar texto en el proyecto (grep) |
| `Espacio fb` | N | Explorador de archivos (nvim-tree) |
| `Espacio fh` | N | Archivos recientes |
| `Espacio fl` | N | Buscar \label{} y encabezados \section… en el proyecto |

### Edición rápida: tablas, matrices y texto

| Atajo | Modo | Acción |
|---|---|---|
| `Alt+j` | N,V | Mover línea / bloque seleccionado abajo |
| `Alt+k` | N,V | Mover línea / bloque seleccionado arriba |
| `<` | V | Reducir sangría manteniendo la selección |
| `>` | V | Aumentar sangría manteniendo la selección |
| `Esc` | N | Limpiar resaltado de búsqueda |
| `tt` | N | Duplicar línea |
| `J` | N | Unir líneas sin mover el cursor |
| `Alt+U` | N | Primera letra de la palabra en MAYÚSCULA |
| `Alt+u` | N | Primera letra de la palabra en minúscula |
| `Ctrl+c` | N,V | Copiar línea / selección al portapapeles del sistema |
| `Ctrl+x` | N,V | Cortar línea / selección al portapapeles |
| `Ctrl+p` | N,V | Pegar desde el portapapeles |
| `bf · it` | V | Envolver selección con {\bfseries …} / {\itshape …} (ftplugin/tex.vim) |
| `Espacio a` | V | Envolver selección con \answerinline{…} |

### Ventanas y buffers

| Atajo | Modo | Acción |
|---|---|---|
| `Ctrl+h` | N | Ir a la ventana izquierda |
| `Ctrl+j` | N | Ir a la ventana inferior |
| `Ctrl+k` | N | Ir a la ventana superior |
| `Ctrl+l` | N | Ir a la ventana derecha |
| `Ctrl+↑` | N | Aumentar altura de la ventana |
| `Ctrl+↓` | N | Reducir altura de la ventana |
| `Ctrl+←` | N | Reducir ancho de la ventana |
| `Ctrl+→` | N | Aumentar ancho de la ventana |
| `Shift+h` | N | Buffer anterior (barbar) |
| `Shift+l` | N | Buffer siguiente (barbar) |
| `Espacio q` | N | Cerrar ventana |

### General y sesiones

| Atajo | Modo | Acción |
|---|---|---|
| `Espacio ?` | N | Hoja de atajos LALEX (:LalexHelp) |
| `Espacio w` | N | Guardar archivo |
| `Ctrl+s` | N,I | Guardar (forzado; en I sale de inserción) |
| `q` | N | Guardar si hay cambios y cerrar ventana |
| `Q` | N | Cerrar ventana sin guardar |
| `Espacio ss` | N | Guardar sesión |
| `Espacio sl` | N | Restaurar sesión |
| `Espacio e · h · v · T` | N | which-key: explorador · split abajo · split derecha · :Rg |
| `Espacio b… · Espacio t…` | N | which-key: buffers/pestañas · terminales flotantes |

### LSP y diagnósticos (TexLab)

| Atajo | Modo | Acción |
|---|---|---|
| `gd · gD · gi` | N | Ir a definición · declaración · implementación |
| `gr` | N | Referencias (p. ej. usos de un \label) |
| `K · gK` | N | Documentación flotante · firma |
| `Espacio do` | N | Diagnóstico de la línea |
| `Espacio d[ · Espacio d]` | N | Diagnóstico anterior · siguiente |
| `Espacio dd` | N | Lista de diagnósticos (Telescope) |

### Proyecto de libros/problemas (keystemplatelatex.vim)

| Atajo | Modo | Acción |
|---|---|---|
| `lp` | N | Ir a problemas propuestos (PP) del \chapterfile |
| `lr` | N | Ir a problemas resueltos (PR) del \chapterfile |
| `lf` | N | Ir al formulario del \chapterfile |
| `ld` | N | Abrir el archivo del comando de la línea (\usarproblema, …) |

### Snippets, completado y terminal

| Atajo | Modo | Acción |
|---|---|---|
| `Tab` | I | UltiSnips: expandir snippet / saltar al siguiente campo |
| `Shift+Tab` | I | Completado: anterior · UltiSnips: campo anterior |
| `Ctrl+Espacio · Enter` | I | Completado: abrir menú · confirmar |
| `Ctrl+j · Ctrl+t · Ctrl+g` | I | Copilot: aceptar · siguiente · anterior |
| `<F1> · <F2> · <F3> · <F4>` | N | Floaterm: alternar · siguiente · anterior · nueva |

## Snippets de ingeniería estructural

Archivo: [`nvim/UltiSnips/tex/ingenieria_estructural.snippets`](../nvim/UltiSnips/tex/ingenieria_estructural.snippets). Se escriben en un `.tex` y se expanden con `Tab`; `Tab` / `Shift+Tab` saltan entre campos. Los snippets existentes (`general.snippets`, `algebra_lineal.snippets`, `quimica_general.snippets`) no se modificaron.

| Trigger | Dónde | Resultado |
|---|---|---|
| `bmat` · `pmat` | auto (ya existentes) | `bmatrix` / `pmatrix` vacía; se expanden al escribir, sin `Tab` |
| `Kmat`, `Kmat2`…`Kmat9` | cualquier lugar | Matriz de rigidez `\mathbf{K} = \begin{bmatrix} k_{11} … \end{bmatrix}` de n×n (4 por defecto). El primer campo es el símbolo: escribir `S` produce `s_{ij}` |
| `Tmat`, `Tmat4`, `Tmat6` | cualquier lugar | Matriz de transformación `\mathbf{T}`: 6×6 de pórtico 2D (por defecto) o 4×4 de armadura, con `c = \cos\theta`, `s = \sin\theta` |
| `Fvec`, `uvec3`, `Rvec6`… | cualquier lugar | Vector columna `\{\mathbf{F}\} = \begin{Bmatrix} F_{1} \\ … \end{Bmatrix}` (cualquier letra + `vec` + tamaño opcional, 4 por defecto) |
| `kmat` | texto | Entorno `equation` con `\mathbf{K}\,\mathbf{u} = \mathbf{F}` y `\label{eq:…}` |
| `kmat` | matemático | Solo `\mathbf{K}\,\mathbf{u} = \mathbf{F}` |
| `kpart` | texto | Sistema particionado: bloques `K_ff`, `K_fs`, `K_sf`, `K_ss` · `{u_f; u_s}` = `{F_f; F_s + R}` |
| `tabeng` | texto | `table` centrada con `\caption`, `\label{tab:…}` y `booktabs` (`\toprule`, `\midrule`, `\bottomrule`) |
| `figeng` | texto | `figure` centrada con `\includegraphics[width=0.85\textwidth]{Figuras/…}`, `\caption` y `\label{fig:…}` (copia el nombre). Con el cursor en esa línea, `Alt+f` abre o crea la figura en Illustrator |
| `pdv` | matemático | `\frac{\partial f}{\partial x}` |
| `dv` | matemático | `\frac{\mathrm{d} y}{\mathrm{d} x}` |
| `eqs` | texto | `align` numerado de tres líneas (ΣFx, ΣFy, ΣM_A = 0) con `\label{eq:…}` |
| `verif` | texto | `\[ \frac{D}{C} = \frac{M_u}{\phi M_n} = \frac{d}{c} = 0.80 \le 1.00 \quad \therefore\ \text{Cumple} \]`. El ratio y el veredicto (`Cumple` / `No cumple`) se recalculan mientras escribes demanda y capacidad; acepta coma decimal |

«Texto» = fuera de modo matemático; «matemático» = dentro de `$…$`, `\[…\]`, `equation`, `align`… (detectado por VimTeX).

## Interfaz

| Elemento | Comportamiento |
|---|---|
| Dashboard | Banner LALEX con accesos: `s` sesión reciente · `f` buscar archivo · `w` buscar texto · `r` recientes · `n` nuevo documento LaTeX (plantilla) · `t` documentos LaTeX · `e` explorador · `c` configuración · `h` ayuda de atajos · `q` salir |
| Statusline (lualine) | Archivo · modo en español sobre su color (`NORMAL` verde, `INSERTA` amarillo, `VISUAL` / `V-LÍNEA` / `V-BLOQUE` azul, `COMANDO` morado; también `REEMPLAZAR`, `TERMINAL`); en ventanas estrechas se recorta lo que sigue, nunca el archivo ni el modo · estado VimTeX (`○ TeX` inactivo, `◐ compilando`, `● TeX OK`, `✗ TeX error`) · diagnósticos · servidor LSP · ortografía (`󰓆 ES`) · `∑ conceal` · rama Git · diff · posición |
| Conceal | Activo en `.tex` (`conceallevel=2`); la línea del cursor siempre se muestra como código (`concealcursor=""`). `Espacio lx` lo alterna |
| Números | Híbridos (`number` + `relativenumber`), `cursorline`, `signcolumn=yes`, `scrolloff=6` |
| Párrafos | `wrap` + `linebreak` + `breakindent` con marca `↪` en líneas continuadas |
| Línea de comandos | `:` `/` `?` abren una caja flotante (noice) titulada «Comando» / «Buscar ↓» / «Buscar ↑», con fondo propio. nvim-cmp sugiere en vivo órdenes, rutas y palabras del buffer, sin distinguir mayúsculas (`:PAckerS` → `PackerSync`); `Tab` / `Shift+Tab` eligen y `Enter` ejecuta |
| Quickfix | Compacta (3–8 líneas, sin ajuste de línea); VimTeX no la abre por avisos (`vimtex_quickfix_open_on_warning = 0`) |
| Flotantes | Bordes redondeados en ayuda, diagnósticos y documentación LSP |

## Notas y conflictos conocidos

- **Cambios de esta versión:** `Ctrl+h` / `Ctrl+l` (y `Ctrl+←` / `Ctrl+→`) ya no cambian de buffer: ahora mueven entre ventanas y redimensionan. Para buffers usa `Shift+h` / `Shift+l`. La firma LSP pasó de `Ctrl+k` a `gK`, y la info de nvim-tree de `Ctrl+k` a `gi`.
- **`\answerinline{…}`** pasó de la `a` visual a `Espacio a` (visual): la `a` ya no tapa los objetos de texto de VimTeX (`va$`, `vae`, `vac`…).
- **Visual `it` en `.tex`** (`ftplugin/tex.vim`, `{\itshape …}`): ocupa el objeto de texto `it` (etiquetas HTML/XML), sin efecto práctico en LaTeX.
- **`lp`, `lr`, `lf`, `ld`** (keystemplatelatex.vim) y **`tt`**: al pulsar `l` o `t` solos, Neovim espera 350 ms por si sigue otra tecla.
- **`gr`** (referencias LSP) tapa los atajos por defecto de Neovim `grn`, `gra`, `gri`, `grr`, `grt`.
- **Compilación en Windows:** `Espacio lc` (detener), `:VimtexStop` y salir con `:q` cierran todo el árbol de `latexmk`; al iniciar se cierran los `latexmk -pvc` huérfanos del mismo documento (sesiones cerradas con la X de la terminal), que provocaban `fflush() failed (Invalid argument)`. Si otro Neovim abierto ya compila el mismo documento, `Espacio lc` avisa y no inicia una segunda compilación (se pisarían los archivos de `build\`).
- **Ortografía en español:** si falta `es.utf-8.spl`, al activar `Espacio ls` Neovim ofrece descargarlo en `nvim-data\site\spell`.

## Regenerar las tablas de atajos

```powershell
nvim --headless -c "lua io.stdout:write(require('lalex.help').markdown())" -c "qa!"
```
