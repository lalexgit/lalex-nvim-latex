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


def encontrar_illustrator() -> str | None:
    env_exe = os.environ.get("ILLUSTRATOR_EXE")
    if env_exe and os.path.isfile(env_exe):
        return env_exe

    patron = r"C:\Program Files\Adobe\Adobe Illustrator *\Support Files\Contents\Windows\Illustrator.exe"
    candidatos = sorted(glob.glob(patron), reverse=True)
    return candidatos[0] if candidatos else None


def encontrar_new_file_jsx(illustrator_exe: str) -> Path | None:
    ai_root = Path(illustrator_exe).parents[3]
    patrones = [
        ai_root / "Presets" / "*" / "Secuencias de comandos" / "new_file_leo.jsx",
        ai_root / "Presets" / "*" / "Scripts" / "new_file_leo.jsx",
    ]
    for patron in patrones:
        hallados = glob.glob(str(patron))
        if hallados:
            return Path(hallados[0])
    return None


def extraer_nombre_imagen(linea: str) -> str | None:
    patrones = [
        r"\\image(?:\[[^\]]*\])?\{([^}]+)\}",
        r"\\includegraphics(?:\[[^\]]*\])?\{([^}]+)\}",
        r"\\pgfimage(?:\[[^\]]*\])?\{([^}]+)\}",
    ]
    for patron in patrones:
        m = re.search(patron, linea)
        if m:
            return m.group(1).strip()
    return None


def limpiar_nombre(image_name: str) -> Path:
    limpio = re.sub(r"^\\[a-zA-Z]+/", "", image_name).strip()
    return Path(limpio)


def buscar_archivo(image_name: str, tex_dir: Path) -> Path | None:
    rel = limpiar_nombre(image_name)
    bases = [tex_dir]
    if tex_dir.parent != tex_dir:
        bases.append(tex_dir.parent)

    for base in bases:
        directo = base / rel

        # Prioriza el editable .ai si existe junto al archivo referenciado
        if rel.suffix and rel.suffix.lower() != ".ai":
            ai_hermano = directo.with_suffix(".ai")
            if ai_hermano.is_file():
                return ai_hermano

        if directo.is_file():
            return directo

        stem = rel.with_suffix("")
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


def lanzar_illustrator(illustrator_exe: str, argumento: Path) -> None:
    flags = getattr(subprocess, "DETACHED_PROCESS", 0) | getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0)
    subprocess.Popen([illustrator_exe, str(argumento)], creationflags=flags)


def crear_nueva_figura(illustrator_exe: str, image_name: str, tex_dir: Path) -> int:
    jsx_path = encontrar_new_file_jsx(illustrator_exe)
    if not jsx_path:
        print("Figura no encontrada y tampoco se ubicó new_file_leo.jsx en Illustrator.", file=sys.stderr)
        return 1

    rel = limpiar_nombre(image_name)
    destino_dir = (tex_dir / rel.parent) if rel.parent != Path(".") else (tex_dir / "Figuras")
    destino_dir.mkdir(parents=True, exist_ok=True)

    nombre_base = rel.stem
    bridge_file = Path(tempfile.gettempdir()) / "leo_illustrator_target.txt"
    bridge_file.write_text(f"{destino_dir}\n{nombre_base}\n", encoding="utf-8")

    lanzar_illustrator(illustrator_exe, jsx_path)
    print(f"Creando '{nombre_base}.pdf' en {destino_dir} con Adobe Illustrator...")
    return 0


def main() -> int:
    if len(sys.argv) < 2:
        print("Por favor proporciona la línea del archivo de imagen a abrir.", file=sys.stderr)
        return 1

    linea = sys.argv[1]
    tex_dir = Path(sys.argv[2]) if len(sys.argv) >= 3 else Path.cwd()

    image_name = extraer_nombre_imagen(linea)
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
    sys.exit(main())