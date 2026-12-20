# ============================================================
# LALEX · Cierra los latexmk -pvc huérfanos de un documento
# ------------------------------------------------------------
# En Windows, :VimtexStop (o cerrar la terminal con la X) solo mata el
# cmd.exe que lanzó Neovim: el latexmk -pvc de dentro sigue vigilando el
# .tex sin nadie que lea su salida. En cada guardado recompila, LuaTeX no
# puede escribir en esa salida rota ("fflush() failed (Invalid argument)")
# y sobrescribe build\*.log con el error.
#
# Un latexmk es huérfano si en su cadena de padres ya no hay ningún
# nvim.exe. Se cierra con todo su árbol (cmd, perl, lualatex, biber).
# Los latexmk de otro Neovim abierto no se tocan.
#
# Uso: latexmk-huerfanos.ps1 -Nombre Art_leo_2026_v15.tex
# Escribe el PID de cada latexmk cerrado (uno por línea).
# ============================================================
param(
    [Parameter(Mandatory = $true)][string]$Nombre
)

$todos = @{}
foreach ($p in Get-CimInstance Win32_Process) {
    $todos[[int]$p.ProcessId] = $p
}

foreach ($p in @($todos.Values)) {
    if ($p.Name -ne 'latexmk.exe' -or -not $p.CommandLine) { continue }
    if (-not $p.CommandLine.Contains('-pvc') -or -not $p.CommandLine.Contains($Nombre)) { continue }

    $raiz = $p
    $actual = $p
    $conNvim = $false
    while ($true) {
        $padre = $todos[[int]$actual.ParentProcessId]
        # Sin padre, o PID reutilizado por un proceso posterior: cadena rota
        if (-not $padre -or $padre.CreationDate -gt $actual.CreationDate) { break }
        if ($padre.Name -eq 'nvim.exe') { $conNvim = $true; break }
        if ($padre.Name -eq 'cmd.exe') { $raiz = $padre }
        $actual = $padre
    }

    if (-not $conNvim) {
        & taskkill.exe /PID $raiz.ProcessId /T /F *> $null
        Write-Output $p.ProcessId
    }
}
