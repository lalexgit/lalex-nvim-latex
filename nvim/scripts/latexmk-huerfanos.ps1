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
# Los latexmk de otro Neovim abierto no se tocan: se informan, porque dos
# compilaciones del mismo documento se pisan los archivos de build\.
#
# Uso: latexmk-huerfanos.ps1 -Nombre Art_leo_2026_v15.tex [-NvimPropio <pid>]
# Escribe una línea por latexmk encontrado:
#   huerfano <pid latexmk>            cerrado con todo su árbol
#   otro <pid latexmk> <pid nvim>     de otro Neovim abierto (no se toca)
# ============================================================
param(
    [Parameter(Mandatory = $true)][string]$Nombre,
    [int]$NvimPropio = 0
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
    $nvim = $null
    while ($true) {
        $padre = $todos[[int]$actual.ParentProcessId]
        # Sin padre, o PID reutilizado por un proceso posterior: cadena rota
        if (-not $padre -or $padre.CreationDate -gt $actual.CreationDate) { break }
        if ($padre.Name -eq 'nvim.exe') { $nvim = $padre; break }
        if ($padre.Name -eq 'cmd.exe') { $raiz = $padre }
        $actual = $padre
    }

    if (-not $nvim) {
        & taskkill.exe /PID $raiz.ProcessId /T /F *> $null
        Write-Output "huerfano $($p.ProcessId)"
    } elseif ($NvimPropio -ne 0 -and [int]$nvim.ProcessId -ne $NvimPropio) {
        Write-Output "otro $($p.ProcessId) $($nvim.ProcessId)"
    }
}
