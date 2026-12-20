<#
.SYNOPSIS
    Instalador LALEX (Neovim + LaTeX + SumatraPDF + Adobe Illustrator) para Windows.

.DESCRIPTION
    1. Verifica los prerrequisitos y muestra un resumen de lo que hay y lo que falta.
    2. Instala la configuracion de Neovim en %LOCALAPPDATA%\nvim (respalda la anterior).
    3. Instala latex\.latexmkrc en %USERPROFILE% (respalda el anterior).
    4. Copia las bibliotecas de simbolos (.ai) a la carpeta de Simbolos del usuario
       de la version mas reciente de Illustrator (respalda las que cambien).
    5. Copia todos los scripts .jsx a Presets\<idioma>\Secuencias de comandos
       (requiere PowerShell como Administrador).
    6. Indica la linea de busqueda inversa para SumatraPDF.

.PARAMETER DryRun
    Simula la instalacion: detecta y muestra cada paso sin copiar, mover ni
    sobrescribir ningun archivo.

.EXAMPLE
    .\install.ps1 -DryRun
.EXAMPLE
    .\install.ps1
#>
[CmdletBinding()]
param(
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$root  = $PSScriptRoot
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
# Sin caracteres no ASCII en el codigo: PowerShell 5.1 lee los .ps1 sin BOM como ANSI
$iAcute   = [char]0x00ED
$simbolos = "S${iAcute}mbolos"

# ---------------------------------------------------------------- utilidades
function Write-Paso([string]$texto) {
    Write-Host ""
    Write-Host "== $texto ==" -ForegroundColor Cyan
}

function Invoke-Accion([string]$descripcion, [scriptblock]$accion) {
    if ($DryRun) {
        Write-Host "  [SIMULADO] $descripcion" -ForegroundColor DarkYellow
    } else {
        & $accion
        Write-Host "  [OK] $descripcion" -ForegroundColor Green
    }
}

function Get-PrimeraLinea([string]$exe, [string[]]$argumentos) {
    # Lee toda la salida (cortar la tuberia con -First mata el proceso y deja
    # $LASTEXITCODE en 255) y devuelve solo la primera linea
    try {
        $salida = @(& $exe @argumentos 2>$null)
        $global:LASTEXITCODE = 0
        if ($salida.Count -gt 0) { return ("" + $salida[0]).Trim() }
        return ""
    } catch {
        return ""
    }
}

function Find-Comando([string[]]$nombres) {
    foreach ($n in $nombres) {
        $c = Get-Command $n -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($c) { return $c.Source }
    }
    return $null
}

function Get-ProgramFiles {
    $lista = @()
    foreach ($v in @($env:ProgramW6432, $env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if ($v -and ($lista -notcontains $v)) { $lista += $v }
    }
    return $lista
}

function Find-Illustrator {
    # Devuelve la instalacion mas reciente que tenga Illustrator.exe (2022 ... 2026+)
    $candidatos = @()
    foreach ($pf in Get-ProgramFiles) {
        $base = Join-Path $pf "Adobe"
        if (-not (Test-Path $base)) { continue }
        Get-ChildItem $base -Directory -Filter "Adobe Illustrator*" -ErrorAction SilentlyContinue | ForEach-Object {
            $exe = Join-Path $_.FullName "Support Files\Contents\Windows\Illustrator.exe"
            if (Test-Path $exe) {
                $anio = 0
                if ($_.Name -match "(\d{4})") { $anio = [int]$Matches[1] }
                $candidatos += [pscustomobject]@{ Raiz = $_.FullName; Exe = $exe; Anio = $anio; Nombre = $_.Name }
            }
        }
    }
    if ($env:ILLUSTRATOR_EXE -and (Test-Path $env:ILLUSTRATOR_EXE)) {
        $raiz = (Get-Item $env:ILLUSTRATOR_EXE).Directory.Parent.Parent.Parent.FullName
        $candidatos += [pscustomobject]@{ Raiz = $raiz; Exe = $env:ILLUSTRATOR_EXE; Anio = 9999; Nombre = "ILLUSTRATOR_EXE" }
    }
    return $candidatos | Sort-Object Anio -Descending | Select-Object -First 1
}

function Find-SumatraPDF {
    $c = Find-Comando @("SumatraPDF")
    if ($c) { return $c }
    $rutas = @(
        (Join-Path $env:LOCALAPPDATA "SumatraPDF\SumatraPDF.exe")
    )
    foreach ($pf in Get-ProgramFiles) { $rutas += (Join-Path $pf "SumatraPDF\SumatraPDF.exe") }
    foreach ($r in $rutas) { if (Test-Path $r) { return $r } }
    foreach ($hive in @("HKLM:", "HKCU:")) {
        $k = "$hive\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\SumatraPDF.exe"
        if (Test-Path $k) {
            $v = (Get-ItemProperty $k -ErrorAction SilentlyContinue)."(default)"
            if ($v -and (Test-Path $v.Trim('"'))) { return $v.Trim('"') }
        }
    }
    return $null
}

function Find-CarpetaSimbolos {
    # %APPDATA%\Adobe\Adobe Illustrator <NN> Settings\<idioma>\x64\Simbolos (o Symbols)
    $ajustes = Get-ChildItem (Join-Path $env:APPDATA "Adobe") -Directory -Filter "Adobe Illustrator * Settings" -ErrorAction SilentlyContinue |
        Sort-Object { if ($_.Name -match "(\d+)") { [int]$Matches[1] } else { 0 } } -Descending |
        Select-Object -First 1
    if (-not $ajustes) { return $null }
    $idioma = Get-ChildItem $ajustes.FullName -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match "^[a-z]{2}_[A-Z]{2}$" } | Select-Object -First 1
    if (-not $idioma) { return $null }
    $es = Join-Path $idioma.FullName "x64\$simbolos"
    $en = Join-Path $idioma.FullName "x64\Symbols"
    if ((Test-Path $en) -and -not (Test-Path $es)) { return $en }
    return $es
}

function Copy-ConRespaldo([string]$origen, [string]$destino) {
    # Copia; si el destino existe y es distinto, lo respalda con sufijo .bak_<fecha>
    if (Test-Path $destino) {
        $hOrigen  = (Get-FileHash $origen).Hash
        $hDestino = (Get-FileHash $destino).Hash
        if ($hOrigen -eq $hDestino) { return "igual" }
        Copy-Item $destino "$destino.bak_$stamp" -Force
        Copy-Item $origen $destino -Force
        return "actualizado (respaldo .bak_$stamp)"
    }
    Copy-Item $origen $destino -Force
    return "nuevo"
}

# ---------------------------------------------------------------- 1. prerrequisitos
if ($DryRun) {
    Write-Host "LALEX - MODO SIMULACION (-DryRun): no se copia ni se sobrescribe nada." -ForegroundColor Yellow
}
Write-Paso "1. Prerrequisitos"

$ai      = Find-Illustrator
$sumatra = Find-SumatraPDF
$nvim    = Find-Comando @("nvim")
$git     = Find-Comando @("git")
$python  = Find-Comando @("python", "py")
$pdflatex = Find-Comando @("pdflatex")
$latexmk = Find-Comando @("latexmk")
$gs      = Find-Comando @("gswin64c", "rungs")

$req = @(
    [pscustomobject]@{ Componente = "Neovim";      Obligatorio = $true;  Ruta = $nvim;     Detalle = $(if ($nvim) { Get-PrimeraLinea $nvim @("--version") } else { "winget install Neovim.Neovim" }) },
    [pscustomobject]@{ Componente = "Git";         Obligatorio = $true;  Ruta = $git;      Detalle = $(if ($git) { Get-PrimeraLinea $git @("--version") } else { "winget install Git.Git" }) },
    [pscustomobject]@{ Componente = "Python 3";    Obligatorio = $true;  Ruta = $python;   Detalle = $(if ($python) { Get-PrimeraLinea $python @("--version") } else { "winget install Python.Python.3.12" }) },
    [pscustomobject]@{ Componente = "TeX Live";    Obligatorio = $true;  Ruta = $pdflatex; Detalle = $(if ($pdflatex) { (Get-PrimeraLinea $pdflatex @("--version")) + $(if ($latexmk) { " + latexmk" } else { " (falta latexmk)" }) } else { "https://tug.org/texlive/" }) },
    [pscustomobject]@{ Componente = "Ghostscript"; Obligatorio = $false; Ruta = $gs;       Detalle = $(if ($gs) { Split-Path $gs -Leaf } else { "gswin64c (ghostscript.com) o rungs de TeX Live; lo usa LaTeX.jsx" }) },
    [pscustomobject]@{ Componente = "SumatraPDF";  Obligatorio = $false; Ruta = $sumatra;  Detalle = $(if ($sumatra) { "visor de VimTeX" } else { "winget install SumatraPDF.SumatraPDF" }) },
    [pscustomobject]@{ Componente = "Illustrator"; Obligatorio = $false; Ruta = $(if ($ai) { $ai.Exe } else { $null }); Detalle = $(if ($ai) { $ai.Nombre } else { "opcional: figuras con Alt+f y scripts .jsx" }) }
)

$faltanObligatorios = 0
foreach ($r in $req) {
    if ($r.Ruta) {
        Write-Host ("  [x] {0,-12} {1}" -f $r.Componente, $r.Detalle) -ForegroundColor Green
    } elseif ($r.Obligatorio) {
        $faltanObligatorios++
        Write-Host ("  [ ] {0,-12} FALTA (obligatorio): {1}" -f $r.Componente, $r.Detalle) -ForegroundColor Red
    } else {
        Write-Host ("  [ ] {0,-12} no encontrado (opcional): {1}" -f $r.Componente, $r.Detalle) -ForegroundColor DarkYellow
    }
}
if ($faltanObligatorios -gt 0) {
    Write-Warning "Faltan $faltanObligatorios componentes obligatorios: la configuracion se instala igual, pero instalalos antes de usar LALEX."
}

$id = [Security.Principal.WindowsIdentity]::GetCurrent()
$isAdmin = ([Security.Principal.WindowsPrincipal] $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

# ---------------------------------------------------------------- 2. Neovim
Write-Paso "2. Configuracion de Neovim"
$nvimSrc = Join-Path $root "nvim"
$nvimDst = Join-Path $env:LOCALAPPDATA "nvim"
if (Test-Path $nvimDst) {
    $backup = "${nvimDst}_backup_$stamp"
    Invoke-Accion "Respaldar configuracion previa en $backup" { Move-Item $nvimDst $backup }
}
Invoke-Accion "Copiar nvim\ en $nvimDst" { Copy-Item $nvimSrc $nvimDst -Recurse -Force }

# ---------------------------------------------------------------- 3. latexmk
Write-Paso "3. latexmk"
$latexSrc = Join-Path $root "latex\.latexmkrc"
$latexDst = Join-Path $env:USERPROFILE ".latexmkrc"
if (Test-Path $latexDst) {
    Invoke-Accion "Respaldar $latexDst en .latexmkrc.bak_$stamp" { Copy-Item $latexDst "${latexDst}.bak_$stamp" -Force }
}
Invoke-Accion "Copiar .latexmkrc en $latexDst" { Copy-Item $latexSrc $latexDst -Force }

# ---------------------------------------------------------------- 4. simbolos .ai
Write-Paso "4. Bibliotecas de simbolos de Illustrator"
$symDst = Find-CarpetaSimbolos
$bibliotecas = @(Get-ChildItem (Join-Path $root "illustrator\simbolos") -Filter "*.ai" -File -ErrorAction SilentlyContinue)
if (-not $symDst) {
    Write-Warning "No se encontro la configuracion de Illustrator en %APPDATA%\Adobe (abre Illustrator una vez y vuelve a ejecutar)."
} elseif ($bibliotecas.Count -eq 0) {
    Write-Host "  (no hay bibliotecas .ai en illustrator\simbolos)"
} else {
    Write-Host "  Destino: $symDst"
    if (-not (Test-Path $symDst)) {
        Invoke-Accion "Crear $symDst" { New-Item -ItemType Directory -Path $symDst -Force | Out-Null }
    }
    foreach ($b in $bibliotecas) {
        $dst = Join-Path $symDst $b.Name
        $estado = if (Test-Path $dst) { if ((Get-FileHash $b.FullName).Hash -eq (Get-FileHash $dst).Hash) { "igual" } else { "cambiara (con respaldo)" } } else { "nueva" }
        if ($estado -eq "igual") {
            Write-Host "  [=] $($b.Name) ya esta al dia"
        } else {
            $origen = $b.FullName
            Invoke-Accion "$($b.Name): $estado" { [void](Copy-ConRespaldo $origen $dst) }
        }
    }
}

# ---------------------------------------------------------------- 5. scripts .jsx
Write-Paso "5. Scripts .jsx de Illustrator"
$jsxSrc = @(Get-ChildItem (Join-Path $root "illustrator\scripts") -Filter "*.jsx" -File)
$jsxDst = $null
if ($ai) {
    $jsxDst = Get-ChildItem (Join-Path $ai.Raiz "Presets") -Directory -ErrorAction SilentlyContinue |
        ForEach-Object {
            foreach ($sub in @("Secuencias de comandos", "Scripts")) {
                $p = Join-Path $_.FullName $sub
                if (Test-Path $p) { $p }
            }
        } | Select-Object -First 1
}
if (-not $jsxDst) {
    Write-Warning "No se encontro la carpeta Presets\<idioma>\Secuencias de comandos de Illustrator."
} else {
    Write-Host "  Destino: $jsxDst"
    Write-Host ("  Scripts: " + (($jsxSrc | ForEach-Object { $_.Name }) -join ", "))
    if ($DryRun) {
        Write-Host "  [SIMULADO] Copiar $($jsxSrc.Count) scripts .jsx$(if (-not $isAdmin) { ' (requerira PowerShell como Administrador)' })" -ForegroundColor DarkYellow
    } elseif ($isAdmin) {
        foreach ($f in $jsxSrc) { Copy-Item $f.FullName (Join-Path $jsxDst $f.Name) -Force }
        Write-Host "  [OK] $($jsxSrc.Count) scripts instalados (reinicia Illustrator para verlos en Archivo > Secuencias de comandos)" -ForegroundColor Green
    } else {
        Write-Warning "Para instalar los .jsx en $jsxDst ejecuta este script en PowerShell como Administrador."
    }
}

# ---------------------------------------------------------------- 6. resumen
Write-Paso "6. Siguientes pasos"
$pyw = if ($python) { Join-Path (Split-Path $python) "pythonw.exe" } else { "pythonw.exe" }
if (-not (Test-Path $pyw)) { $pyw = "pythonw.exe" }
Write-Host "  - Abre nvim y ejecuta :PackerSync (PC nueva o actualizacion)."
Write-Host "  - SumatraPDF > Configuracion > Opciones > Busqueda inversa:"
Write-Host "      `"$pyw`" `"$nvimDst\vimtex_inverse.pyw`" %l `"%f`""
Write-Host "  - Illustrator > Archivo > Secuencias de comandos > LALEX_Generar_Simbolos_Estructurales"
Write-Host "    crea la biblioteca de simbolos estructurales (docs\GUIA_GRAFICAS_ESTRUCTURALES.md)."
if ($DryRun) {
    Write-Host "`nSimulacion terminada: no se modifico ningun archivo." -ForegroundColor Yellow
} else {
    Write-Host "`nInstalacion completada." -ForegroundColor Green
}
exit 0
