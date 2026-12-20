import os
import shutil
import subprocess
import sys
from pathlib import Path

if len(sys.argv) < 3:
    sys.exit(0)

line = sys.argv[1]
filepath = sys.argv[2].replace("'", "''")

nvim = shutil.which("nvim") or r"C:\Program Files\Neovim\bin\nvim.exe"
local_app_data = os.environ.get("LOCALAPPDATA", "")
vimtex_rtp = (
    Path(local_app_data)
    / "nvim-data"
    / "site"
    / "pack"
    / "packer"
    / "start"
    / "vimtex"
).as_posix()

subprocess.run(
    [
        nvim,
        "--headless",
        "-u", "NONE",
        "--cmd", f"set rtp^={vimtex_rtp}",
        "-c", f"source {vimtex_rtp}/plugin/vimtex.vim",
        "-c", f"VimtexInverseSearch {line} '{filepath}'",
        "-c", "qa!",
    ],
    creationflags=subprocess.CREATE_NO_WINDOW,
)