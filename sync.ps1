<#
.SYNOPSIS
    Sincroniza hacia el repositorio los cambios hechos en el equipo (inverso de install.ps1).

.DESCRIPTION
    Copia al repositorio, solo si el contenido cambio (hash SHA-256):
      * %LOCALAPPDATA%\nvim\            -> nvim\               (archivos nuevos o modificados)
      * %USERPROFILE%\.latexmkrc        -> latex\.latexmkrc
      * scripts .jsx de Illustrator     -> illustrator\scripts\ (solo los que ya estan en el repo)
      * bibliotecas .ai de Simbolos     -> illustrator\simbolos\ (las del repo y simbolos_estructurales_lalex.ai)
    Respeta .gitignore (git check-ignore), nunca borra archivos del repositorio y al
    final muestra `git status -s` para revisar antes de hacer commit.

.PARAMETER DryRun
    Muestra que se copiaria sin modificar nada.

.PARAMETER Forzar
    Copia aunque el archivo del repositorio sea mas reciente que el local (por
    defecto se omite para no pisar cambios del repo que aun no se instalaron).

.EXAMPLE
    .\sync.ps1 -DryRun
.EXAMPLE
    .\sync.ps1
#>
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$Forzar
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$iAcute   = [char]0x00ED
$simbolos = "S${iAcute}mbolos"
$BIBLIOTECA_LALEX = "simbolos_estructurales_lalex.ai"

$script:copiados = 0
$script:iguales  = 0
$script:omitidosRepo = 0
# Archivos eliminados a proposito en la historia del repo: no se resucitan
$script:borrados = @(& git -C $root log --diff-filter=D --name-only --pretty=format: 2>$null | Where-Object { $_ })
$global:LASTEXITCODE = 0

function Write-Paso([string]$texto) {
    Write-Host ""
    Write-Host "== $texto ==" -ForegroundColor Cyan
}

function Test-Ignorado([string[]]$rutasRelativas) {
    # Devuelve el subconjunto de rutas (relativas al repo, con /) que .gitignore excluye
    # Se pasan como argumentos en lotes: por la tuberia de PowerShell 5.1 git
    # recibe CRLF y el \r final impide que coincidan los patrones de .gitignore
    $ignorados = @()
    if (-not $rutasRelativas) { return $ignorados }
    for ($i = 0; $i -lt $rutasRelativas.Count; $i += 40) {
        $lote = @($rutasRelativas[$i..([Math]::Min($i + 39, $rutasRelativas.Count - 1))])
        $ignorados += @(& git -C $root check-ignore -- $lote 2>$null)
    }
    $global:LASTEXITCODE = 0
    return $ignorados
}

function Sync-Archivo([string]$origen, [string]$relRepo) {
    $destino = Join-Path $root $relRepo
    if (Test-Path $destino) {
        if ((Get-FileHash $origen).Hash -eq (Get-FileHash $destino).Hash) {
            $script:iguales++
            return
        }
        $estado = "modificado"
        if (-not $Forzar -and (Get-Item $destino).LastWriteTime -gt (Get-Item $origen).LastWriteTime) {
            $script:omitidosRepo++
            Write-Host "  [repo mas reciente, omitido] $relRepo (usa -Forzar o ejecuta install.ps1)" -ForegroundColor DarkGray
            return
        }
    } else {
        $estado = "nuevo"
        if ($script:borrados -contains $relRepo.Replace('\', '/')) {
            $script:omitidosRepo++
            Write-Host "  [borrado en el repo, omitido] $relRepo" -ForegroundColor DarkGray
            return
        }
    }
    $script:copiados++
    if ($DryRun) {
        Write-Host "  [SIMULADO] $estado  $relRepo" -ForegroundColor DarkYellow
    } else {
        $carpeta = Split-Path $destino
        if (-not (Test-Path $carpeta)) { New-Item -ItemType Directory -Path $carpeta -Force | Out-Null }
        Copy-Item $origen $destino -Force
        Write-Host "  [OK] $estado  $relRepo" -ForegroundColor Green
    }
}

function Find-Illustrator {
    $mejor = $null
    foreach ($pf in @($env:ProgramW6432, $env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if (-not $pf) { continue }
        $base = Join-Path $pf "Adobe"
        if (-not (Test-Path $base)) { continue }
        foreach ($d in Get-ChildItem $base -Directory -Filter "Adobe Illustrator*" -ErrorAction SilentlyContinue) {
            if (-not (Test-Path (Join-Path $d.FullName "Support Files\Contents\Windows\Illustrator.exe"))) { continue }
            $anio = 0
            if ($d.Name -match "(\d{4})") { $anio = [int]$Matches[1] }
            if (-not $mejor -or $anio -gt $mejor.Anio) { $mejor = [pscustomobject]@{ Raiz = $d.FullName; Anio = $anio } }
        }
    }
    return $mejor
}

function Find-CarpetaSimbolos {
    $ajustes = Get-ChildItem (Join-Path $env:APPDATA "Adobe") -Directory -Filter "Adobe Illustrator * Settings" -ErrorAction SilentlyContinue |
        Sort-Object { if ($_.Name -match "(\d+)") { [int]$Matches[1] } else { 0 } } -Descending | Select-Object -First 1
    if (-not $ajustes) { return $null }
    $idioma = Get-ChildItem $ajustes.FullName -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match "^[a-z]{2}_[A-Z]{2}$" } | Select-Object -First 1
    if (-not $idioma) { return $null }
    foreach ($n in @($simbolos, "Symbols")) {
        $p = Join-Path $idioma.FullName "x64\$n"
        if (Test-Path $p) { return $p }
    }
    return $null
}

if (-not (Test-Path (Join-Path $root ".git"))) {
    Write-Error "sync.ps1 debe estar en la raiz del repositorio LALEX."
}
if ($DryRun) {
    Write-Host "LALEX - MODO SIMULACION (-DryRun): no se modifica el repositorio." -ForegroundColor Yellow
}

# ---------------------------------------------------------------- 1. Neovim
Write-Paso "1. Neovim: %LOCALAPPDATA%\nvim -> nvim\"
$nvimLocal = Join-Path $env:LOCALAPPDATA "nvim"
if (-not (Test-Path $nvimLocal)) {
    Write-Warning "No existe $nvimLocal (ejecuta install.ps1 primero)."
} else {
    $base = (Resolve-Path $nvimLocal).Path.TrimEnd('\')
    $archivos = @(Get-ChildItem $nvimLocal -Recurse -File -Force |
        Where-Object { $_.FullName -notmatch '\\\.git\\' })
    $pares = @()
    foreach ($f in $archivos) {
        $rel = "nvim/" + $f.FullName.Substring($base.Length + 1).Replace('\', '/')
        $pares += [pscustomobject]@{ Origen = $f.FullName; Rel = $rel }
    }
    $ignorados = Test-Ignorado ($pares | ForEach-Object { $_.Rel })
    $omitidos = 0
    foreach ($p in $pares) {
        if ($ignorados -contains $p.Rel) { $omitidos++; continue }
        Sync-Archivo $p.Origen ($p.Rel.Replace('/', '\'))
    }
    Write-Host "  ($($archivos.Count) archivos revisados, $omitidos excluidos por .gitignore)"
}

# ---------------------------------------------------------------- 2. latexmk
Write-Paso "2. .latexmkrc"
$latexLocal = Join-Path $env:USERPROFILE ".latexmkrc"
if (Test-Path $latexLocal) {
    Sync-Archivo $latexLocal "latex\.latexmkrc"
} else {
    Write-Host "  (no existe $latexLocal)"
}

# ---------------------------------------------------------------- 3. scripts .jsx
Write-Paso "3. Scripts .jsx de Illustrator"
$ai = Find-Illustrator
$jsxLocal = $null
if ($ai) {
    $jsxLocal = Get-ChildItem (Join-Path $ai.Raiz "Presets") -Directory -ErrorAction SilentlyContinue |
        ForEach-Object {
            foreach ($sub in @("Secuencias de comandos", "Scripts")) {
                $p = Join-Path $_.FullName $sub
                if (Test-Path $p) { $p }
            }
        } | Select-Object -First 1
}
if (-not $jsxLocal) {
    Write-Host "  (no se encontro la carpeta de scripts de Illustrator)"
} else {
    # Solo los scripts LALEX que ya estan en el repo: los de Adobe no se importan
    foreach ($f in Get-ChildItem (Join-Path $root "illustrator\scripts") -Filter "*.jsx" -File) {
        $local = Join-Path $jsxLocal $f.Name
        if (Test-Path $local) { Sync-Archivo $local ("illustrator\scripts\" + $f.Name) }
    }
}

# ---------------------------------------------------------------- 4. bibliotecas .ai
Write-Paso "4. Bibliotecas de simbolos (.ai)"
$symLocal = Find-CarpetaSimbolos
if (-not $symLocal) {
    Write-Host "  (no se encontro la carpeta de Simbolos de Illustrator)"
} else {
    $nombres = @(Get-ChildItem (Join-Path $root "illustrator\simbolos") -Filter "*.ai" -File | ForEach-Object { $_.Name })
    if ($nombres -notcontains $BIBLIOTECA_LALEX) { $nombres += $BIBLIOTECA_LALEX }
    foreach ($n in $nombres) {
        $local = Join-Path $symLocal $n
        if (Test-Path $local) { Sync-Archivo $local ("illustrator\simbolos\" + $n) }
    }
}

# ---------------------------------------------------------------- resumen
Write-Paso "Resumen"
if ($DryRun) {
    Write-Host "  $($script:copiados) archivo(s) se copiarian; $($script:iguales) ya estan al dia." -ForegroundColor Yellow
} else {
    Write-Host "  $($script:copiados) archivo(s) copiados; $($script:iguales) ya estaban al dia." -ForegroundColor Green
}
if ($script:omitidosRepo -gt 0) {
    Write-Host "  $($script:omitidosRepo) omitido(s) porque el repositorio es mas reciente o los borro." -ForegroundColor DarkGray
}
Write-Host ""
Write-Host "git status -s:" -ForegroundColor Cyan
& git -C $root status -s
$global:LASTEXITCODE = 0
exit 0
