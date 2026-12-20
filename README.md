# LALEX · Neovim + LaTeX + Adobe Illustrator (Windows)

Entorno portable de escritura técnica y científica en Windows 10/11 integrando **Neovim**, **TeX Live 2026 (LuaLaTeX / VimTeX)**, **SumatraPDF** y **Adobe Illustrator**.

## Estructura del repositorio

- `nvim/` — Configuración de Neovim, dashboard LALEX, UltiSnips y puente Python (`illustrator-figuresLeo.py`).
- `latex/.latexmkrc` — Configuración de `latexmk`.
- `illustrator/scripts/` — `LaTeX.jsx` (vectorizado con Ghostscript), `new_file_leo.jsx` y `basic_script_leo.jsx`.
- `illustrator/simbolos/` — Biblioteca vectorial de símbolos de física y alfabeto griego.
- `install.ps1` — Instalador automático para Windows.
- `docs/ATAJOS.md` — Hoja completa de atajos, snippets de ingeniería estructural e interfaz.

## Requisitos

- Neovim + Git + Python 3
- TeX Live (`pdflatex`, `lualatex`, `latexmk`)
- Ghostscript (`gswin64c.exe` o `rungs.exe` de TeX Live) para vectorizar fórmulas en `LaTeX.jsx`
- SumatraPDF (búsqueda directa e inversa)
- Adobe Illustrator (opcional, para figuras vectoriales con `Alt + f`)

## Instalación en una PC nueva

1. Clonar el repositorio:
   ```powershell
   git clone https://github.com/lalexgit/lalex-nvim-latex.git
   cd lalex-nvim-latex
   ```
2. Ejecutar el instalador en **PowerShell como Administrador**:
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   .\install.ps1
   ```
3. Abrir `nvim` y ejecutar `:PackerSync` para descargar los plugins (también al actualizar: LALEX v2 sustituye `nvim-ts-rainbow2` por `rainbow-delimiters.nvim`).

## Atajos principales

| Atajo | Acción |
| :--- | :--- |
| `Alt + f` | Abre la figura referenciada en `\image` / `\includegraphics` en Illustrator (o la crea nueva en `Figuras\`) |
| `Ctrl + Alt + l` | Indenta el archivo `.tex` con `latexindent` |
| `Alt + g` | Convierte PDF a imágenes (`pdf2img`) |
| `Archivo → Secuencias de comandos → LaTeX` | Compila LaTeX y lo inserta en curvas vectoriales en Illustrator |
| `Espacio ?` o `:LalexHelp` | Hoja de atajos flotante (lista completa en [`docs/ATAJOS.md`](docs/ATAJOS.md)) |