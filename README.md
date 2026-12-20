# LALEX · Neovim + LaTeX + Adobe Illustrator (Windows)

Entorno portable de escritura técnica y científica en Windows 10/11 integrando **Neovim**, **TeX Live 2026 (LuaLaTeX / VimTeX)**, **SumatraPDF** y **Adobe Illustrator**, pensado para libros y memorias de análisis estructural (compañero de LALEX para HP Prime).

## Estructura del repositorio

- `nvim/` — Configuración de Neovim, dashboard LALEX, UltiSnips, puente Python con Illustrator (`scripts/illustrator-figuresLeo.py`), búsqueda inversa de SumatraPDF (`vimtex_inverse.pyw`) y limpieza de compilaciones `latexmk` huérfanas en Windows (`scripts/latexmk-huerfanos.ps1`).
- `latex/.latexmkrc` — Configuración de `latexmk`.
- `illustrator/scripts/` — Scripts `.jsx` (ExtendScript, ECMAScript 3):
  - `new_file_leo.jsx` — figura nueva en mm, CMYK, con capas de ingeniería (`01_Grilla_y_Ejes` … `06_Texto_LaTeX`).
  - `LaTeX.jsx` — compila LaTeX y lo inserta en curvas (Ghostscript), con macros de ingeniería.
  - `exportar_figura_latex.jsx` — ajusta la mesa al dibujo (+1.5 mm) y guarda el PDF para `\includegraphics`.
  - `LALEX_Generar_Simbolos_Estructurales.jsx` — genera 106 símbolos estructurales (apoyos, cargas, vínculos, ejes y la notación de los exámenes).
  - `basic_script_leo.jsx` — documento en blanco con medidas exactas en mm.
- `illustrator/simbolos/` — Bibliotecas de símbolos (`.ai`) que `install.ps1` copia al panel Símbolos de Illustrator:
  - `simbolos_estructurales_lalex.ai` — los 106 símbolos estructurales LALEX que genera `LALEX_Generar_Simbolos_Estructurales.jsx`.
  - `simbolos de física.ai` — símbolos de física y alfabeto griego.
- `install.ps1` — Instalador con verificación de prerrequisitos y modo `-DryRun`.
- `sync.ps1` — Sincroniza los cambios del equipo hacia el repositorio (inverso del instalador).
- `tools/verificar.ps1` — Verificación automatizada (sintaxis, ES3, rutas portables).
- `docs/ATAJOS.md` — Hoja completa de atajos, snippets de ingeniería estructural e interfaz.
- `docs/GUIA_GRAFICAS_ESTRUCTURALES.md` — Flujo paso a paso para dibujar vigas, pórticos y diagramas e integrarlos en LaTeX.

## Requisitos

| Componente | Uso | Obligatorio |
| :--- | :--- | :---: |
| Neovim 0.11+ (probado en 0.13) | Editor | Sí |
| Git | Plugins (packer) y sincronización | Sí |
| Python 3.10+ | Puente con Illustrator, búsqueda inversa | Sí |
| TeX Live (`pdflatex`, `lualatex`, `latexmk`, `latexindent`) | Compilación | Sí |
| Ghostscript (`gswin64c.exe`) o `rungs.exe` de TeX Live | Fórmulas en curvas en `LaTeX.jsx` | Recomendado |
| SumatraPDF | Visor con búsqueda directa e inversa | Recomendado |
| Adobe Illustrator 2022 o posterior (cualquier versión) | Figuras vectoriales con `Alt + f` | Opcional |

`install.ps1` comprueba todo lo anterior y muestra un resumen de lo que está y lo que falta.

## Instalación en una PC nueva

1. Clonar el repositorio:
   ```powershell
   git clone https://github.com/lalexgit/lalex-nvim-latex.git
   cd lalex-nvim-latex
   ```
2. Simular la instalación (no copia ni sobrescribe nada):
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   .\install.ps1 -DryRun
   ```
3. Instalar. En **PowerShell como Administrador** se instalan también los `.jsx` en Illustrator; sin permisos de administrador se instala todo lo demás:
   ```powershell
   .\install.ps1
   ```
   La configuración previa de Neovim se respalda en `%LOCALAPPDATA%\nvim_backup_<fecha>` y las bibliotecas `.ai` que cambien, con sufijo `.bak_<fecha>`.
4. Abrir `nvim` y ejecutar `:PackerSync` (también al actualizar: LALEX v2 sustituye `nvim-ts-rainbow2` por `rainbow-delimiters.nvim`).
5. SumatraPDF → Configuración → Opciones → Búsqueda inversa: pegar la línea que muestra el instalador al final, por ejemplo:
   ```text
   "C:\...\pythonw.exe" "%LOCALAPPDATA%\nvim\vimtex_inverse.pyw" %l "%f"
   ```
6. En Illustrator, reinicia el programa: la biblioteca `simbolos_estructurales_lalex.ai` ya la copió el instalador y aparece en `Panel Símbolos → Bibliotecas de símbolos → Definido por el usuario`. Solo hace falta ejecutar `LALEX_Generar_Simbolos_Estructurales` si cambias el generador (ver la [guía](docs/GUIA_GRAFICAS_ESTRUCTURALES.md)).

## Mantener el repositorio al día

Para llevar a esta PC los cambios subidos desde otra:

```powershell
git pull
.\install.ps1
```

Después reinicia Neovim e Illustrator. `:PackerSync` solo hace falta si cambió la lista de plugins.

Si editas la configuración directamente en el equipo (`%LOCALAPPDATA%\nvim`, `~\.latexmkrc`, scripts de Illustrator o bibliotecas de símbolos):

```powershell
.\sync.ps1 -DryRun   # qué se copiaría
.\sync.ps1           # copia al repo solo lo nuevo o modificado y muestra git status -s
```

`sync.ps1` respeta `.gitignore`, nunca borra archivos del repositorio, no resucita archivos eliminados a propósito y omite los archivos cuya copia del repositorio sea más reciente (usa `-Forzar` para copiarlos igualmente).

Antes de hacer commit puedes comprobar todo con:

```powershell
.\tools\verificar.ps1
```

## Atajos principales

| Atajo | Acción |
| :--- | :--- |
| `Alt + f` | Abre en Illustrator la figura de `\image` / `\includegraphics` bajo el cursor (o la crea nueva en `Figuras\` con capas de ingeniería) |
| `Ctrl + Alt + l` | Indenta el archivo `.tex` con `latexindent` |
| `Alt + g` | Convierte PDF a imágenes (`pdf2img`) |
| `Espacio ?` o `:LalexHelp` | Hoja de atajos flotante (lista completa en [`docs/ATAJOS.md`](docs/ATAJOS.md)) |

## Scripts de Illustrator

| Menú `Archivo → Secuencias de comandos` | Acción |
| :--- | :--- |
| `new_file_leo` | Figura nueva (mm, CMYK, capas `01_Grilla_y_Ejes` … `06_Texto_LaTeX`) guardada como PDF editable |
| `LaTeX` | Compila LaTeX (con `\vect`, `\mat`, `\dv`, `\pdv`, `\kN`, `\kNm`, `\MPa`, `\grados`…) y lo inserta en curvas en `06_Texto_LaTeX` |
| `exportar_figura_latex` | Ajusta la mesa al dibujo con margen y guarda el PDF limpio para `\includegraphics` |
| `LALEX_Generar_Simbolos_Estructurales` | Genera los símbolos estructurales LALEX en el panel Símbolos |
| `basic_script_leo` | Documento en blanco de `ancho x alto` mm |

## Variables de entorno opcionales

| Variable | Efecto |
| :--- | :--- |
| `ILLUSTRATOR_EXE` | Ruta a `Illustrator.exe` si no está en `Program Files\Adobe` |
| `LALEX_JSX_DIR` | Carpeta con `new_file_leo.jsx` si no se instaló en Illustrator |
| `LALEX_ILLUSTRATOR_DRY=1` | `Alt + f` informa lo que haría sin abrir Illustrator (pruebas) |

## Solución de problemas

| Síntoma | Causa y solución |
| :--- | :--- |
| La quickfix muestra `(file io): fflush() failed (Invalid argument)` y `Fatal error occurred, no output PDF file produced!`, el PDF no se actualiza o compila «a la segunda» | Un `latexmk -pvc` huérfano de una sesión anterior (Neovim cerrado con la X de la terminal) sigue vigilando el `.tex` y su salida ya no existe. LALEX lo cierra solo al iniciar la compilación con `Espacio lc`; `:VimtexStop` y salir con `:q` ya detienen el árbol completo. Si persiste: `:VimtexStop`, `:VimtexClean` y `Espacio lc`. |
| «Otro Neovim abierto (PID …) ya compila …» al pulsar `Espacio lc` | Ya hay otra ventana de Neovim compilando el mismo documento. Dos compilaciones a la vez se pisan `build\*.aux`, `.bcf` y `.pdf` (aparecen errores como `\oddpage^^@` o un `.bcf` cortado) y se relanzan una a otra sin fin. Cierra esa ventana con `:q` o detén allí la compilación con `Espacio lc`. Si quedaron archivos dañados: `:VimtexClean` y `Espacio lc`. Para permitirlo igualmente: `:let g:lalex_permitir_compilacion_doble = 1`. |
| La figura del PDF no coincide con la de `Figuras\` | El PDF no se ha recompilado (ver la fila anterior). La figura se lee siempre de `Figuras\`; no hay copias en `build\`. |

Más casos de Illustrator, `LaTeX.jsx` y SumatraPDF en la [guía de gráficas](docs/GUIA_GRAFICAS_ESTRUCTURALES.md#9-solución-de-problemas).
