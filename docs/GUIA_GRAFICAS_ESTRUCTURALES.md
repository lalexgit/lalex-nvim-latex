# Guía · Gráficas estructurales con LALEX (Illustrator + LaTeX)

Flujo para dibujar vigas, pórticos, cargas y diagramas en Adobe Illustrator con los símbolos de LALEX e integrarlos en un documento LaTeX compilado con VimTeX y visto en SumatraPDF. Los símbolos reproducen todo lo que LALEX dibuja en la HP Prime, para que la figura del libro o la memoria coincida con lo que se ve en la calculadora.

## 1. Preparación (una sola vez)

1. Instala el entorno (ver [README](../README.md)): `.\install.ps1 -DryRun` y después `.\install.ps1` en PowerShell **como Administrador**, para que los `.jsx` queden en `Archivo → Secuencias de comandos`.
2. Reinicia Illustrator. `install.ps1` ya copió `illustrator\simbolos\simbolos_estructurales_lalex.ai` (106 símbolos) a la carpeta de Símbolos del usuario (`%APPDATA%\Adobe\Adobe Illustrator <NN> Settings\<idioma>\x64\Símbolos`): está en `Panel Símbolos → Bibliotecas de símbolos → Definido por el usuario → simbolos_estructurales_lalex`.
3. Solo si cambias el generador, vuelve a crear la biblioteca:
   - En Illustrator ejecuta `Archivo → Secuencias de comandos → LALEX_Generar_Simbolos_Estructurales`. Se crea el muestrario y los símbolos quedan en `Ventana → Símbolos`.
   - Al final el script ofrece guardar `simbolos_estructurales_lalex.ai` en esa carpeta de Símbolos. Acepta y reinicia Illustrator.
   - `.\sync.ps1` copia la biblioteca nueva al repositorio (`illustrator\simbolos\`) para tenerla en todas tus PC.

## 2. Flujo de trabajo

```text
Neovim (.tex)                     Illustrator                          LaTeX / SumatraPDF
─────────────                     ───────────                          ──────────────────
\includegraphics{Figuras/viga} ─▶ Alt+f → new_file_leo.jsx
                                  · documento mm, CMYK, capas 01…06
                                  · guarda Figuras/viga.pdf (editable)
                                  dibujar estructura + símbolos
                                  LaTeX.jsx → rótulos en curvas
                                  exportar_figura_latex.jsx ─────────▶ Espacio l c (compilar)
                                  · mesa ajustada al dibujo + 1.5 mm    SumatraPDF se actualiza
Alt+f otra vez ─────────────────▶ reabre Figuras/viga.pdf para editar
```

1. En Neovim escribe la figura: `Espacio i f` inserta la plantilla y el snippet `figeng` crea el entorno completo. Ambos ponen `width=0.85\textwidth`; quítalo si dibujas a tamaño final (sección 3):
   ```latex
   \begin{figure}[htbp]
     \centering
     \includegraphics{Figuras/viga-continua}
     \caption{Viga continua con carga uniforme.}
     \label{fig:viga-continua}
   \end{figure}
   ```
2. Con el cursor sobre la línea del `\includegraphics` pulsa **`Alt + f`**:
   - si `Figuras/viga-continua.pdf` (o `.ai`) existe, se abre en Illustrator;
   - si no existe, se crea `Figuras/` si hace falta y Illustrator abre un documento nuevo con las capas de ingeniería, ya guardado como `Figuras/viga-continua.pdf`.
3. Dibuja en las capas (sección 4) arrastrando los símbolos desde el panel.
4. Rótulos y fórmulas: `Archivo → Secuencias de comandos → LaTeX` (por ejemplo `$q = 12\kNpm$` o `$\mat{K}\vect{u}=\vect{F}$`). El resultado se convierte a curvas y se inserta en la capa `06_Texto_LaTeX`.
5. Al terminar: `Archivo → Secuencias de comandos → exportar_figura_latex` (margen 1.5 mm por defecto). Ajusta la mesa al dibujo visible y guarda el PDF.
6. En Neovim compila con `Espacio l c`; SumatraPDF muestra la figura. Doble clic en SumatraPDF salta a la línea en Neovim (búsqueda inversa).

## 3. Escala y estilo editorial

**Dibuja a tamaño final** (ancho ≤ `\textwidth`, unos 150 mm en A4 con márgenes de 2.5 cm) e incluye la figura **sin** `width=`. Así los grosores de línea y el tamaño de los rótulos LaTeX (en `\small`) coinciden con el texto del documento. Si escalas con `width=0.8\textwidth`, también escalas trazos y letras.

| Elemento | Capa | Trazo | Color |
| :--- | :--- | :--- | :--- |
| Ejes de replanteo, grilla | `01_Grilla_y_Ejes` | 0.5 pt, trazo-punto `5 1.2 0.8 1.2` | Gris K55 |
| Barras (vigas, columnas) | `02_Estructura` | 1.5 pt | Negro K100 |
| Apoyos, rótulas, resortes | `03_Apoyos_y_Vinculos` | Símbolos (1 pt; achurado 0.5 pt a 45°) | Negro K100 |
| Cargas | `04_Cargas_y_Diagramas` | Símbolos (vástago 0.75 pt, cabeza cerrada) | Negro K100 |
| Diagramas N, V, M | `04_Cargas_y_Diagramas` | Contorno 0.75 pt; relleno (+) `LALEX Diagrama (+)`, (−) `LALEX Diagrama (-)` | C20 / M20 |
| Deformada | `04_Cargas_y_Diagramas` | 0.75 pt discontinua `3 1.5` | Negro o gris K55 |
| Cotas | `05_Cotas` | Símbolo `Cota` (0.5 pt, trazos oblicuos) | Negro K100 |
| Rótulos y fórmulas | `06_Texto_LaTeX` | `LaTeX.jsx` (en curvas) | Negro K100 |

Las muestras `LALEX …` ya vienen en cada documento nuevo (`Ventana → Muestras`, grupo LALEX). Los rellenos (+)/(−) son las versiones claras del azul y el magenta que usa LALEX para los diagramas en la HP Prime.

## 4. Las capas

| Capa | Contenido |
| :--- | :--- |
| `01_Grilla_y_Ejes` | Ejes A, B, C… (símbolo `Burbuja de eje`), niveles, grilla auxiliar. Oculta lo que no deba salir antes de exportar. |
| `02_Estructura` | Barras y muros. Activa por defecto. |
| `03_Apoyos_y_Vinculos` | Apoyos, rótulas, liberaciones, resortes, brazos rígidos. |
| `04_Cargas_y_Diagramas` | Cargas, reacciones, diagramas, deformadas, signos (+)/(−). |
| `05_Cotas` | Cotas y referencias de corte. |
| `06_Texto_LaTeX` | Rótulos generados con `LaTeX.jsx`. |

`exportar_figura_latex` solo mide las **capas visibles**: oculta la grilla auxiliar y queda fuera del PDF y de la mesa de trabajo.

## 5. Ejemplo · viga continua con carga uniforme

1. `\includegraphics{Figuras/viga-continua}` → `Alt + f`.
2. Capa `02_Estructura`: herramienta Pluma con `Mayús` para una línea horizontal de 120 mm, trazo 1.5 pt. Activa `Ver → Guías inteligentes`.
3. Capa `03_Apoyos_y_Vinculos`: arrastra `Apoyo fijo articulado` al extremo izquierdo y `Apoyo movil rodillo` al apoyo central y al derecho. El **centro del símbolo es el nudo**: con las guías inteligentes encaja en el extremo de la barra.
4. Capa `04_Cargas_y_Diagramas`: arrastra `Carga distribuida uniforme modulo` sobre la barra y repite el módulo con `Alt + arrastrar` (o `Objeto → Transformar → Mover` con 20 mm horizontal y `Copiar`, después `Ctrl + D`). El paso de las flechas se mantiene entre módulos.
5. Capa `05_Cotas`: símbolo `Cota` para cada luz. Rompe el vínculo (`Panel Símbolos → Romper vínculo`) para cambiar la `L` por la luz real, o pon la cota con `LaTeX.jsx` (`$L_1 = 6.00\m$`).
6. Capa `06_Texto_LaTeX`: `LaTeX.jsx` con `$q = 12\kNpm$` y colócalo sobre la carga.
7. `exportar_figura_latex` y compila.

## 6. Ejemplo · pórtico con su diagrama de momentos

1. Estructura en `02_Estructura`: columnas y viga (1.5 pt).
2. Bases `Apoyo empotrado horizontal`; nudos internos `Rotula interna M0` si LALEX los define con M = 0.
3. Cargas: `Carga puntual` (gírala con `R` para cargas horizontales; mantén `Mayús` para ir en pasos de 45°), `Momento horario`/`antihorario`.
4. Diagrama de momentos en `04_Cargas_y_Diagramas`, sobre una copia de la geometría:
   - dibuja la curva del diagrama con la Pluma, perpendicular a cada barra, con la escala elegida (por ejemplo 1 mm = 5 kN·m);
   - cierra el contorno con la barra y rellena con `LALEX Diagrama (+)` o `(-)` según el signo; contorno 0.75 pt;
   - añade `Signo positivo`/`Signo negativo` y los valores extremos con `LaTeX.jsx` (`$M_{max} = 45.3\kNm$`).
5. Para comparar con la HP Prime usa el mismo convenio de signos y los mismos ejes que el resultado de LALEX que ilustras. En barras espaciales usa el símbolo `Ejes locales 1-2-3` (1 rojo, 2 verde, 3 azul, igual que LALEX).
6. Deformada: copia de la geometría con trazo discontinuo `3 1.5` y escala exagerada indicada en el pie de figura.

## 7. Símbolos y su equivalente en LALEX

| Panel Símbolos (`LALEX · …`) | Elemento de LALEX en la HP Prime |
| :--- | :--- |
| Apoyo empotrado horizontal / vertical | Apoyo tipo 1 (empotrado) |
| Apoyo fijo articulado | Apoyo tipo 2 (fijo) |
| Apoyo movil rodillo | Apoyo tipo 3 (móvil) |
| Apoyo elastico lineal | Apoyo tipo 4 (E. lineal, resorte a tierra) |
| Apoyo elastico rotacional | Apoyo tipo 5 (E. rotación) |
| Apoyo guiado patin horizontal / vertical | Apoyo tipo 6 (empotramiento móvil) |
| Asentamiento impuesto | Asentamientos δx, δy, θ |
| Nudo | Nudo |
| Rotula interna M0 | Liberación M = 0 |
| Liberacion cortante V0 | Liberación V = 0 (deslizadera) |
| Liberacion axial N0 | Liberación N = 0 (manguito telescópico) |
| Resorte lineal / Resorte rotacional | Resortes en barra y en rótula |
| Brazo rigido | Barras EA∞ / EI∞ / RIG |
| Carga puntual · Momento horario / antihorario | Cargas en nudo (Fx, Fy, Mz) y en barra (puntual, momento) |
| Carga distribuida uniforme / triangular / trapezoidal | Carga distribuida (uniforme, triangular, trapezoidal) |
| Temperatura | Temperatura Ts / Ti |
| Error de fabrica | Error de fábrica ΔL, Δv, θ0 |
| Tandem HL-93 · Camion HL-93 | Cargas móviles HL-93 (líneas de influencia) |
| Reaccion | Reacciones en apoyos |
| Signo positivo / negativo | Diagramas N, V, M |
| Ejes locales 1-2-3 · Sistema global X-Y / X-Y-Z | Ejes locales de barra y globales (2D y 3D) |
| Centro de masa CM · Centro de rigidez CR | Diafragma rígido (CM, CR) |
| Burbuja de eje · Nivel | Ejes de planta y niveles de piso |
| Linea de corte A-A · Quiebre de barra · Cota | Anotaciones de plano |

### Notación de los exámenes (`LALEX-doc/examenes`)

Símbolos añadidos para dibujar todas las figuras de los exámenes de Análisis Estructural I y II y de las pruebas de LALEX.

| Panel Símbolos (`LALEX · …`) | Uso en los exámenes |
| :--- | :--- |
| Apoyo fijo inclinado · Apoyo movil inclinado | Apoyos sobre superficie inclinada θ |
| Apoyo fijo colgado · Apoyo fijo en muro · Apoyo movil en muro | Apoyos en techo y en muro vertical |
| Rodillo simple · Apoyo sobre rodillos | Rodillo de un círculo y placa sobre rodillos |
| Patin contra muro · Patin contra muro con resorte | Empotramiento móvil contra muro (rodillos), con resorte a tierra |
| Apoyo movil con resorte horizontal · Resortes biaxiales kx ky | Apoyos elásticos combinados |
| Resorte colgado · Resorte inclinado | Resortes a techo y a tierra inclinados |
| Apoyo fijo con resorte rotacional | Pasador con resorte kθ |
| Giro impuesto · Asentamiento acotado | Giro φ y asentamiento Δ de apoyo |
| Rotula rellena · Rotula con resorte rotacional | Rótula de punto lleno; rótula con resorte kθ |
| Resorte rotacional entre barras · Resorte entre nudos | Resortes de unión kθ y k |
| Link axial · Link transversal · Link rotacional | Links de LALEX (colores de la HP Prime) |
| Biela articulada · Doble rotula en nudo | Barras de armadura y nudos con dos pasadores |
| Cruce sin conexion · Nudo rigido | Barras que se cruzan sin unirse; continuidad |
| Carga puntual inclinada | Carga con ángulo θ |
| Distribuida normal a barra inclinada · Distribuida axial | Cargas en ejes locales |
| Distribuida en proyeccion horizontal · Distribuida compuesta · Distribuida lateral | Cargas en proyección, triangular + uniforme, laterales |
| Momento de arco amplio · Reaccion momento | Momentos aplicados y reacciones momento |
| Temperatura uniforme · Gradiente termico en el peralte | ΔT uniforme y ±ΔT/2 en caras |
| Error de fabricacion por flexion | Defecto de fabricación Δ por flexión |
| Vector momento · Momento torsor | Parrillas: momentos con doble flecha y torsores |
| Redundante momento · Redundante en corte | Redundantes X del método de flexibilidad |
| GDL lineal · GDL rotacional · GDL vector de giro | Coordenadas / grados de libertad numerados |
| Numero de barra cuadro / circulo · Nudo rotulado | Numeración de barras y nudos |
| Orientacion de barra i-j · Deformada · Convencion de signos | Sentido i → j, elástica, +N +V +M |
| Eje saliente · Eje entrante · Angulo · Angulo recto · Paralelismo | Anotaciones geométricas |
| Corte ondulado · Origen de coordenada · Cota con flechas · Valor en caja · Centroide | Cortes, tramos x, cotas y resultados |
| Columna rectangular / circular en planta · Placa en L en planta | Plantas de edificios |
| Identificador de portico · GDL de diafragma rigido · Seccion rectangular | Pórticos P1…, GDL del diafragma, sección b × h |

Para cambiar un símbolo en todas sus apariciones: doble clic en él en el panel Símbolos, edítalo y sal del modo de edición. Para modificar solo un ejemplar: `Romper vínculo`.

## 8. Macros disponibles en `LaTeX.jsx`

| Macro | Resultado |
| :--- | :--- |
| `\vect{u}`, `\mat{K}`, `\matT{T}`, `\inv{K}` | **u**, **K**, **T**ᵀ, **K**⁻¹ |
| `\vv{F}` | Vector con flecha (TikZ) |
| `\dd`, `\dv{M}{x}`, `\ddv{w}{x}`, `\pdv{u}{x}`, `\pddv{w}{x}` | Diferenciales y derivadas |
| `\sen`, `\tg` | Funciones en español |
| `\kN`, `\kNm`, `\kNpm`, `\tf`, `\tfm`, `\tfpm`, `\kgf` | Unidades de fuerza |
| `\kPa`, `\MPa`, `\GPa`, `\m`, `\cm`, `\mm`, `\rad` | Otras unidades |
| `\grados`, `\unit{kN}` | Grados, unidad en redonda |
| `\EI`, `\EA`, `\GJ`, `\Mu`, `\Vu`, `\Pu` | Rigideces y esfuerzos de diseño |

Si `pdflatex` falla, el script muestra el error del `.log` y la línea de tu código que lo provoca.

## 9. Solución de problemas

| Síntoma | Causa y solución |
| :--- | :--- |
| `Alt + f` no hace nada | Mira el aviso de Neovim. Si Illustrator no está en `Program Files\Adobe`, define `ILLUSTRATOR_EXE`. Prueba sin abrir Illustrator con `$env:LALEX_ILLUSTRATOR_DRY=1` antes de lanzar `nvim`. |
| «No se encontró new_file_leo.jsx» | Ejecuta `install.ps1` como Administrador o define `LALEX_JSX_DIR` apuntando a `illustrator\scripts` del repositorio. |
| Aviso de script externo al abrir | Aparece solo la primera vez: `new_file_leo.jsx` lo desactiva al ejecutarse. Acéptalo. |
| El texto de `LaTeX.jsx` queda como fuente, no en curvas | Falta Ghostscript: instala `gswin64c` o asegúrate de que `rungs` (TeX Live) está en el `PATH`. El script avisa cuando ocurre. |
| La mesa de trabajo incluye cosas que no deberían salir | Oculta esas capas u objetos antes de `exportar_figura_latex`; solo se mide lo visible. |
| Aviso de pdfTeX «multiple pdfs with page group» | Inofensivo (transparencias). En pdfLaTeX: `\pdfsuppresswarningpagegroup=1`; en LuaLaTeX: `\pdfvariable suppresswarningpagegroup=1`. |
| La búsqueda inversa no salta | Revisa la línea de SumatraPDF que muestra `install.ps1` y el registro `%TEMP%\lalex_vimtex_inverse.log`. |
| La figura nueva no aparece en el PDF y la quickfix dice `fflush() failed (Invalid argument)` | Un `latexmk` huérfano de una sesión anterior impide recompilar. Pulsa `Espacio lc`: LALEX lo cierra y compila. Si persiste: `:VimtexStop`, `:VimtexClean` y `Espacio lc` (ver el [README](../README.md#solución-de-problemas)). |
