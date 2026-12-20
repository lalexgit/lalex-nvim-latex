<#
.SYNOPSIS
    Verificacion automatizada de LALEX (sin modificar nada).

.DESCRIPTION
    1. Analiza la sintaxis de todos los .ps1 con el parser de PowerShell.
    2. Compila todos los .py y .pyw con python -m py_compile (en una carpeta temporal).
    3. Auditoria ES3 de los .jsx (ExtendScript): sin let, const, =>, plantillas con
       acento grave, .forEach, .map, .filter, .trim, .includes, comas finales ni otras
       APIs ES5+ (JSON, Object.keys, .reduce, .some, .every, Array.isArray, .bind)
       ni palabras reservadas de ES3 usadas como identificadores. Los comentarios,
       cadenas y expresiones regulares se ignoran.
    4. Busca rutas de usuario fijas (C:\Users\<nombre>, /home/<nombre>, /Users/<nombre>)
       y archivos temporales versionados en Git.
    Devuelve 0 si todo esta bien y 1 si hay fallos.

.EXAMPLE
    .\tools\verificar.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$fallos = 0

function Write-Titulo([string]$t) { Write-Host ""; Write-Host "== $t ==" -ForegroundColor Cyan }
function Write-Ok([string]$t)     { Write-Host "  [OK] $t" -ForegroundColor Green }
function Write-Fallo([string]$t)  { Write-Host "  [FALLO] $t" -ForegroundColor Red; $script:fallos++ }

# Rutas con tildes sin comillas ni escapes octales (core.quotepath=off + UTF-8)
$codificacionPrevia = [Console]::OutputEncoding
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$versionados = @(& git -C $root -c core.quotepath=off ls-files --cached --others --exclude-standard)
[Console]::OutputEncoding = $codificacionPrevia
$global:LASTEXITCODE = 0

# ---------------------------------------------------------------- 1. PowerShell
Write-Titulo "1. Sintaxis PowerShell"
foreach ($rel in $versionados | Where-Object { $_ -match '\.ps1$' }) {
    $tokens = $null
    $errores = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $root $rel), [ref]$tokens, [ref]$errores)
    if ($errores.Count -eq 0) { Write-Ok $rel } else { Write-Fallo "$rel : $($errores[0].Message) (linea $($errores[0].Extent.StartLineNumber))" }
}

# ---------------------------------------------------------------- 2. Python
Write-Titulo "2. python -m py_compile"
$python = Get-Command python -ErrorAction SilentlyContinue
if (-not $python) {
    Write-Fallo "python no esta en el PATH"
} else {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("lalex_pyc_" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    foreach ($rel in $versionados | Where-Object { $_ -match '\.pyw?$' }) {
        # Se compila una copia .py en una carpeta temporal: no deja __pycache__ en el repo
        $copia = Join-Path $tmp (([IO.Path]::GetFileNameWithoutExtension($rel)) + ".py")
        Copy-Item (Join-Path $root $rel) $copia -Force
        $salida = & $python.Source -m py_compile $copia 2>&1
        if ($LASTEXITCODE -eq 0) { Write-Ok $rel } else { Write-Fallo "$rel : $salida" }
    }
    Remove-Item $tmp -Recurse -Force
    $global:LASTEXITCODE = 0
}

# ---------------------------------------------------------------- 3. ES3
function Remove-RuidoJs([string]$s) {
    # Sustituye comentarios, cadenas y regex por espacios (conserva los saltos de linea)
    $sb = New-Object System.Text.StringBuilder
    $n = $s.Length
    $i = 0
    $ultimo = ''   # ultimo caracter significativo de codigo
    while ($i -lt $n) {
        $c = $s[$i]
        $sig = if ($i + 1 -lt $n) { $s[$i + 1] } else { [char]0 }
        if ($c -eq '/' -and $sig -eq '/') {
            while ($i -lt $n -and $s[$i] -ne "`n") { [void]$sb.Append(' '); $i++ }
            continue
        }
        if ($c -eq '/' -and $sig -eq '*') {
            $fin = $s.IndexOf('*/', $i + 2)
            if ($fin -lt 0) { $fin = $n - 2 }
            for ($k = $i; $k -lt $fin + 2; $k++) { if ($s[$k] -eq "`n") { [void]$sb.Append("`n") } else { [void]$sb.Append(' ') } }
            $i = $fin + 2
            continue
        }
        if ($c -eq '"' -or $c -eq "'") {
            [void]$sb.Append('"')
            $i++
            while ($i -lt $n -and $s[$i] -ne $c -and $s[$i] -ne "`n") {
                if ($s[$i] -eq '\') { $i++ }
                $i++
            }
            [void]$sb.Append('"')
            $i++
            $ultimo = '"'
            continue
        }
        if ($c -eq '/' -and ($ultimo -eq '' -or '(,=:[!&|?{};+-*%<>~^'.Contains([string]$ultimo) -or ($sb.ToString() -match '(return|typeof)\s*$'))) {
            # Literal de expresion regular
            [void]$sb.Append('/R/')
            $i++
            $enClase = $false
            while ($i -lt $n -and $s[$i] -ne "`n") {
                if ($s[$i] -eq '\') { $i += 2; continue }
                if ($s[$i] -eq '[') { $enClase = $true }
                elseif ($s[$i] -eq ']') { $enClase = $false }
                elseif ($s[$i] -eq '/' -and -not $enClase) { break }
                $i++
            }
            $i++
            while ($i -lt $n -and $s[$i] -match '[gimy]') { $i++ }
            $ultimo = 'R'
            continue
        }
        [void]$sb.Append($c)
        if (-not [char]::IsWhiteSpace($c)) { $ultimo = $c }
        $i++
    }
    return $sb.ToString()
}

Write-Titulo "3. Auditoria ES3 de los .jsx"
$reglas = [ordered]@{
    "let"                    = '\blet\b'
    "const"                  = '\bconst\b'
    "funcion flecha =>"      = '=>'
    "plantilla con acento grave" = '`'
    ".forEach"               = '\.forEach\b'
    ".map"                   = '\.map\b'
    ".filter"                = '\.filter\b'
    ".trim"                  = '\.trim\b'
    ".includes"              = '\.includes\b'
    "coma final"             = ',\s*[\]\}]'
    "API ES5+"               = '\bJSON\.|\bObject\.(keys|create|defineProperty|freeze)\b|\.reduce\b|\.some\b|\.every\b|\bArray\.isArray\b|\.bind\s*\(|\.lastIndexOf\b|\bDate\.now\b'
    "reservada ES3"          = '\b(class|enum|export|extends|import|super|implements|interface|package|private|protected|public|static|yield|abstract|boolean|byte|char|double|final|float|goto|int|long|native|short|synchronized|throws|transient|volatile|debugger)\b'
}
$jsx = @($versionados | Where-Object { $_ -match '\.jsx$' })
foreach ($rel in $jsx) {
    $texto = [IO.File]::ReadAllText((Join-Path $root $rel))
    $limpio = Remove-RuidoJs $texto
    $lineas = $limpio -split "`n"
    $hallazgos = @()
    foreach ($nombre in $reglas.Keys) {
        for ($ln = 0; $ln -lt $lineas.Count; $ln++) {
            if ($lineas[$ln] -match $reglas[$nombre]) { $hallazgos += "$nombre (linea $($ln + 1))" }
        }
    }
    # Coma final que cruza lineas: ",\n   ]"
    if ($limpio -match ',\s*\r?\n\s*[\]\}]') { $hallazgos += "coma final (multilinea)" }
    if ($hallazgos.Count -eq 0) { Write-Ok "$rel (0 hallazgos)" } else { Write-Fallo "$rel : $($hallazgos -join '; ')" }
}

# ---------------------------------------------------------------- 4. portabilidad
Write-Titulo "4. Rutas de usuario fijas y temporales versionados"
$patronRuta = '[A-Za-z]:[\\/]+Users[\\/]+(?!Public\b)[A-Za-z0-9._ -]+[\\/]|/home/[a-z_][a-z0-9_-]*|/Users/[A-Za-z][A-Za-z0-9._-]*/'
$conRutas = @()
foreach ($rel in $versionados) {
    if ($rel -match '\.(ai|pdf|png|jpg|jpeg|ico|zip)$') { continue }
    $ruta = Join-Path $root $rel
    if (-not (Test-Path $ruta)) { continue }
    $n = 0
    foreach ($linea in [IO.File]::ReadAllLines($ruta)) {
        $n++
        if ($linea -match $patronRuta) { $conRutas += "${rel}:$n  $($linea.Trim())" }
    }
}
if ($conRutas.Count -eq 0) { Write-Ok "0 rutas de usuario fijas" } else { foreach ($c in $conRutas) { Write-Fallo "ruta fija: $c" } }

$temporales = @($versionados | Where-Object { $_ -match '(\.(bak|tmp|swp|log|aux|pyc|synctex\.gz)|~)$|(^|/)__pycache__/|packer_compiled\.lua$|\.bak_\d' })
if ($temporales.Count -eq 0) { Write-Ok "0 archivos temporales versionados" } else { foreach ($t in $temporales) { Write-Fallo "temporal versionado: $t" } }

Write-Host ""
if ($fallos -eq 0) {
    Write-Host "Verificacion completa: 0 fallos." -ForegroundColor Green
    exit 0
}
Write-Host "Verificacion completa: $fallos fallo(s)." -ForegroundColor Red
exit 1
