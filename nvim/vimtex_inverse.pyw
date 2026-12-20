"""Búsqueda inversa SumatraPDF -> Neovim (VimTeX).

Configuración en SumatraPDF (Opciones -> Búsqueda inversa):
    pythonw "%LOCALAPPDATA%\\nvim\\vimtex_inverse.pyw" %l "%f"

Lanza un Neovim mínimo que ejecuta :VimtexInverseSearch, el cual salta a la
línea en la instancia de Neovim que tiene abierto el .tex. Funciona con rutas
con espacios y tildes. Si algo falla, deja el detalle en
%TEMP%\\lalex_vimtex_inverse.log (pythonw no tiene consola).
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
import traceback
from pathlib import Path

LOG = Path(tempfile.gettempdir()) / "lalex_vimtex_inverse.log"


def registrar(mensaje: str) -> None:
    try:
        with LOG.open("a", encoding="utf-8") as f:
            f.write(mensaje.rstrip() + "\n")
    except OSError:
        pass


def encontrar_nvim() -> str | None:
    en_path = shutil.which("nvim")
    if en_path:
        return en_path
    for var, sub in (
        ("ProgramW6432", r"Neovim\bin\nvim.exe"),
        ("ProgramFiles", r"Neovim\bin\nvim.exe"),
        ("LOCALAPPDATA", r"Programs\Neovim\bin\nvim.exe"),
        ("USERPROFILE", r"scoop\shims\nvim.exe"),
        ("ChocolateyInstall", r"bin\nvim.exe"),
    ):
        base = os.environ.get(var)
        if base:
            candidato = Path(base) / sub
            if candidato.is_file():
                return str(candidato)
    return None


def encontrar_vimtex() -> Path | None:
    """Carpeta del plugin VimTeX instalado por packer (o lazy)."""
    datos = []
    if os.environ.get("XDG_DATA_HOME"):
        datos.append(Path(os.environ["XDG_DATA_HOME"]) / "nvim-data")
    if os.environ.get("LOCALAPPDATA"):
        datos.append(Path(os.environ["LOCALAPPDATA"]) / "nvim-data")
    for base in datos:
        for sub in (
            ("site", "pack", "packer", "start", "vimtex"),
            ("site", "pack", "packer", "opt", "vimtex"),
            ("lazy", "vimtex"),
        ):
            p = base.joinpath(*sub)
            if (p / "plugin" / "vimtex.vim").is_file():
                return p
    return None


def vim_str(texto: str) -> str:
    """Cadena Vim entre comillas simples."""
    return "'" + texto.replace("'", "''") + "'"


def main(argv: list[str]) -> int:
    if len(argv) < 3:
        return 0
    try:
        linea = int(argv[1])
    except ValueError:
        registrar(f"Línea no válida: {argv[1]!r}")
        return 1
    archivo = os.path.abspath(argv[2])

    nvim = encontrar_nvim()
    if not nvim:
        registrar("No se encontró nvim.exe (agrégalo al PATH).")
        return 1

    vimtex = encontrar_vimtex()
    if vimtex:
        # Neovim mínimo: solo VimTeX, sin la configuración completa (rápido).
        rtp = vim_str(vimtex.as_posix())
        cmd = [
            nvim, "--headless", "-u", "NONE", "-i", "NONE", "-n",
            "--cmd", f"let &runtimepath = {rtp} . ',' . &runtimepath",
            "--cmd", "filetype plugin on",
            "-c", "runtime plugin/vimtex.vim",
        ]
    else:
        # Respaldo: configuración del usuario (más lento, pero funciona).
        cmd = [nvim, "--headless", "-i", "NONE", "-n"]
    cmd += ["-c", f"VimtexInverseSearch {linea} {vim_str(archivo)}", "-c", "qa!"]

    flags = getattr(subprocess, "CREATE_NO_WINDOW", 0)
    resultado = subprocess.run(cmd, creationflags=flags, capture_output=True, text=True,
                               encoding="utf-8", errors="replace", timeout=30)
    if resultado.returncode != 0 or resultado.stderr.strip():
        registrar(f"{' '.join(cmd)}\n{resultado.stderr}")
    return resultado.returncode


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv))
    except Exception:  # pythonw: sin consola, deja rastro en el log
        registrar(traceback.format_exc())
        sys.exit(1)
