"""Puente LALEX  Neovim (Alt+f) -> Adobe Illustrator.

Uso:
    python illustrator-figuresLeo.py "<linea .tex>" [<carpeta del .tex>] [<columna>]

* Reconoce ``\\includegraphics``, ``\\includegraphics*``, ``\\image`` y
  ``\\pgfimage``, con o sin opciones ``[...]``. Si la linea tiene varias
  figuras, elige la que esta bajo la columna del cursor (1-based).
* Busca el archivo en la carpeta del .tex, en su carpeta padre, en las
  carpetas de ``\\graphicspath`` y en ``Figuras/`` (y variantes). Si existe un
  ``.ai`` hermano, abre el editable.
* Si no existe, crea la carpeta (``Figuras/`` o la subcarpeta indicada) y
  lanza Illustrator con ``new_file_leo.jsx``, que crea el documento con capas
  de ingenieria y lo guarda como PDF editable.
* Detecta cualquier version instalada de Illustrator (2022 ... 2026+): variable
  ``ILLUSTRATOR_EXE``, carpetas de Program Files y registro de Windows.

Variables de entorno opcionales:
    ILLUSTRATOR_EXE        ruta a Illustrator.exe (tiene prioridad).
    LALEX_JSX_DIR          carpeta con new_file_leo.jsx.
    LALEX_ILLUSTRATOR_DRY  si vale 1, no lanza Illustrator: solo informa.
"""
from __future__ import annotations

import glob
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")

EXTENSIONES = [".ai", ".pdf", ".svg", ".eps", ".png", ".jpg", ".jpeg"]
SUBCARPETAS = ["Figuras", "figuras", "Figures", "figures", "graphics", "images", "img", ""]
CARPETA_NUEVAS = "Figuras"
JSX_NUEVA_FIGURA = "new_file_leo.jsx"
BRIDGE_NOMBRE = "leo_illustrator_target.txt"

# \includegraphics[opc]{ruta}, \includegraphics*[a][b]{ruta}, \image{ruta}, \pgfimage[...]{ruta}
RE_FIGURA = re.compile(
    r"\\(?P<cmd>includegraphics|image|pgfimage)\*?\s*"
    r"(?:\[(?:[^\[\]{}]|\{[^{}]*\})*\]\s*)*"
    r"\{(?P<ruta>[^{}]+)\}"
)
RE_GRAPHICSPATH = re.compile(r"\\graphicspath\s*\{((?:\s*\{[^{}]*\})+)\s*\}")


# ----------------------------------------------------------------------------
# Adobe Illustrator
# ----------------------------------------------------------------------------

def _version_illustrator(exe: str) -> int:
    """Año de la versión a partir de 'Adobe Illustrator 2025' (o 'CC 2019')."""
    m = re.search(r"Adobe Illustrator[^\\/]*?(\d{4})", exe, re.IGNORECASE)
    return int(m.group(1)) if m else 0


def _carpetas_program_files() -> list[Path]:
    vistos: list[Path] = []
    for var in ("ProgramW6432", "ProgramFiles", "ProgramFiles(x86)"):
        valor = os.environ.get(var)
        if valor:
            p = Path(valor)
            if p not in vistos:
                vistos.append(p)
    return vistos


def _illustrator_registro() -> list[str]:
    try:
        import winreg  # solo Windows
    except ImportError:
        return []
    clave = r"SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\Illustrator.exe"
    hallados = []
    for raiz in (winreg.HKEY_LOCAL_MACHINE, winreg.HKEY_CURRENT_USER):
        try:
            with winreg.OpenKey(raiz, clave) as k:
                valor, _ = winreg.QueryValueEx(k, "")
                if valor:
                    hallados.append(str(valor).strip('"'))
        except OSError:
            pass
    return hallados


def candidatos_illustrator() -> list[str]:
    candidatos: list[str] = []
    for pf in _carpetas_program_files():
        patron = pf / "Adobe" / "Adobe Illustrator*" / "Support Files" / "Contents" / "Windows" / "Illustrator.exe"
        candidatos.extend(glob.glob(str(patron)))
    candidatos.extend(_illustrator_registro())
    unicos: list[str] = []
    for c in candidatos:
        if os.path.isfile(c) and os.path.normcase(c) not in (os.path.normcase(u) for u in unicos):
            unicos.append(c)
    # La version mas reciente primero; a igual año, la ruta sin "Beta".
    unicos.sort(key=lambda c: (_version_illustrator(c), "beta" not in c.lower()), reverse=True)
    return unicos


def encontrar_illustrator() -> str | None:
    env_exe = os.environ.get("ILLUSTRATOR_EXE")
    if env_exe and os.path.isfile(env_exe):
        return env_exe
    candidatos = candidatos_illustrator()
    return candidatos[0] if candidatos else None


def _raiz_illustrator(illustrator_exe: str) -> Path:
    # ...\Adobe Illustrator 2025\Support Files\Contents\Windows\Illustrator.exe
    return Path(illustrator_exe).parents[3]


def encontrar_jsx(nombre: str, illustrator_exe: str) -> Path | None:
    carpetas: list[Path] = []
    env_dir = os.environ.get("LALEX_JSX_DIR")
    if env_dir:
        carpetas.append(Path(env_dir))

    raices = [_raiz_illustrator(illustrator_exe)]
    for otro in candidatos_illustrator():
        r = _raiz_illustrator(otro)
        if r not in raices:
            raices.append(r)
    for raiz in raices:
        for sub in ("Secuencias de comandos", "Scripts"):
            carpetas.extend(Path(p) for p in glob.glob(str(raiz / "Presets" / "*" / sub)))

    # Ejecutando desde el repositorio: <repo>/nvim/scripts -> <repo>/illustrator/scripts
    carpetas.append(Path(__file__).resolve().parents[2] / "illustrator" / "scripts")

    for carpeta in carpetas:
        candidato = carpeta / nombre
        if candidato.is_file():
            return candidato
    return None


def lanzar_illustrator(illustrator_exe: str, argumento: Path) -> None:
    if os.environ.get("LALEX_ILLUSTRATOR_DRY") == "1":
        print(f"[dry-run] {illustrator_exe} {argumento}")
        return
    flags = getattr(subprocess, "DETACHED_PROCESS", 0) | getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0)
    subprocess.Popen(
        [illustrator_exe, str(argumento)],
        creationflags=flags,
        close_fds=True,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


# ----------------------------------------------------------------------------
# LaTeX
# ----------------------------------------------------------------------------

def extraer_nombre_imagen(linea: str, columna: int | None = None) -> str | None:
    """Ruta de la figura de la línea; con columna (1-based), la más cercana."""
    coincidencias = list(RE_FIGURA.finditer(linea))
    if not coincidencias:
        return None
    elegida = coincidencias[0]
    if columna is not None and len(coincidencias) > 1:
        c = columna - 1
        elegida = min(
            coincidencias,
            key=lambda m: 0 if m.start() <= c < m.end() else min(abs(c - m.start()), abs(c - m.end())),
        )
    return elegida.group("ruta").strip()


def limpiar_nombre(image_name: str) -> Path:
    # Quita macros de carpeta como \figdir/ y normaliza separadores
    limpio = re.sub(r"^\\[a-zA-Z@]+\s*/?", "", image_name).strip().strip('"')
    limpio = limpio.replace("\\", "/")
    return Path(limpio)


def carpetas_graphicspath(tex_dir: Path) -> list[Path]:
    """Carpetas declaradas con \\graphicspath{{a/}{b/}} en los .tex de tex_dir."""
    carpetas: list[Path] = []
    for tex in sorted(tex_dir.glob("*.tex"))[:20]:
        try:
            texto = tex.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        for m in RE_GRAPHICSPATH.finditer(texto):
            for ruta in re.findall(r"\{([^{}]*)\}", m.group(1)):
                ruta = ruta.strip()
                if ruta:
                    p = Path(ruta.replace("\\", "/"))
                    p = p if p.is_absolute() else tex_dir / p
                    if p not in carpetas:
                        carpetas.append(p)
    return carpetas


def buscar_archivo(image_name: str, tex_dir: Path) -> Path | None:
    rel = limpiar_nombre(image_name)
    bases = [tex_dir]
    if tex_dir.parent != tex_dir:
        bases.append(tex_dir.parent)
    bases.extend(p for p in carpetas_graphicspath(tex_dir) if p not in bases)

    for base in bases:
        directo = base / rel

        # Prioriza el editable .ai si existe junto al archivo referenciado
        if rel.suffix and rel.suffix.lower() != ".ai":
            ai_hermano = directo.with_suffix(".ai")
            if ai_hermano.is_file():
                return ai_hermano

        if directo.is_file():
            return directo

        stem = rel.with_suffix("") if rel.suffix.lower() in EXTENSIONES else rel
        for sub in SUBCARPETAS:
            carpeta = base / sub if sub else base
            if not carpeta.is_dir():
                continue
            for ext in EXTENSIONES:
                for candidato in (carpeta / f"{stem}{ext}", carpeta / f"{stem.name}{ext}"):
                    if candidato.is_file():
                        return candidato
            if rel.suffix:
                exacto = carpeta / rel.name
                if exacto.is_file():
                    return exacto

    return None


def carpeta_destino(rel: Path, tex_dir: Path) -> Path:
    if rel.is_absolute():
        return rel.parent
    if rel.parent != Path("."):
        return tex_dir / rel.parent
    return tex_dir / CARPETA_NUEVAS


def crear_nueva_figura(illustrator_exe: str, image_name: str, tex_dir: Path) -> int:
    jsx_path = encontrar_jsx(JSX_NUEVA_FIGURA, illustrator_exe)
    if not jsx_path:
        print(
            f"La figura no existe y no se encontró {JSX_NUEVA_FIGURA} "
            "(ejecuta install.ps1 como Administrador o define LALEX_JSX_DIR).",
            file=sys.stderr,
        )
        return 1

    rel = limpiar_nombre(image_name)
    destino_dir = carpeta_destino(rel, tex_dir).resolve()
    destino_dir.mkdir(parents=True, exist_ok=True)

    nombre_base = rel.stem if rel.suffix.lower() in EXTENSIONES else rel.name
    bridge_file = Path(tempfile.gettempdir()) / BRIDGE_NOMBRE
    # UTF-8 sin BOM: new_file_leo.jsx lo lee con encoding = "UTF-8"
    bridge_file.write_text(f"{destino_dir}\n{nombre_base}\n", encoding="utf-8", newline="\n")

    lanzar_illustrator(illustrator_exe, jsx_path)
    destino = destino_dir / f"{nombre_base}.pdf"
    print(f"Creando '{destino.name}' en {destino_dir} con Adobe Illustrator...")
    if rel.suffix and rel.suffix.lower() not in (".pdf", ".ai"):
        print(
            f"Aviso: la línea pide '{rel.name}', pero la figura nueva se guarda como PDF. "
            f"Cambia la referencia a '{rel.with_suffix('.pdf').as_posix()}' o quita la extensión.",
            file=sys.stderr,
        )
    return 0


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print("Por favor proporciona la línea del archivo de imagen a abrir.", file=sys.stderr)
        return 1

    linea = argv[1]
    tex_dir = Path(argv[2]) if len(argv) >= 3 and argv[2] else Path.cwd()
    columna = None
    if len(argv) >= 4:
        try:
            columna = int(argv[3])
        except ValueError:
            columna = None

    image_name = extraer_nombre_imagen(linea, columna)
    if not image_name:
        print("No se encontró \\image{...}, \\includegraphics{...} ni \\pgfimage{...} en esta línea.", file=sys.stderr)
        return 1

    illustrator_exe = encontrar_illustrator()
    if not illustrator_exe:
        print("No se encontró Adobe Illustrator instalado (define ILLUSTRATOR_EXE si usa otra ruta).", file=sys.stderr)
        return 1

    archivo = buscar_archivo(image_name, tex_dir)
    if archivo:
        lanzar_illustrator(illustrator_exe, archivo)
        print(f"Abriendo {archivo.name} en Adobe Illustrator...")
        return 0

    return crear_nueva_figura(illustrator_exe, image_name, tex_dir)


if __name__ == "__main__":
    sys.exit(main(sys.argv))
