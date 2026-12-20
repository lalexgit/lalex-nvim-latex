[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$root  = $PSScriptRoot
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

# 1. Neovim
$nvimDst = Join-Path $env:LOCALAPPDATA "nvim"
if (Test-Path $nvimDst) {
    $backup = "${nvimDst}_backup_$stamp"
    Write-Host "Respaldando configuracion previa de Neovim en: $backup"
    Move-Item $nvimDst $backup
}
Copy-Item (Join-Path $root "nvim") $nvimDst -Recurse -Force
Write-Host "[OK] Neovim instalado en $nvimDst"

# 2. .latexmkrc
$latexDst = Join-Path $env:USERPROFILE ".latexmkrc"
if (Test-Path $latexDst) { Copy-Item $latexDst "${latexDst}.bak_$stamp" -Force }
Copy-Item (Join-Path $root "latex\.latexmkrc") $latexDst -Force
Write-Host "[OK] .latexmkrc instalado en $latexDst"

# 3. Biblioteca de simbolos de Illustrator
$aiSettings = Get-ChildItem "$env:APPDATA\Adobe\Adobe Illustrator * Settings" -Directory -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending | Select-Object -First 1
if ($aiSettings) {
    $localeDir = Get-ChildItem $aiSettings.FullName -Directory | Select-Object -First 1
    if ($localeDir) {
        $symDst = Join-Path $localeDir.FullName "x64\Símbolos"
        if (-not (Test-Path $symDst)) {
            $symAlt = Join-Path $localeDir.FullName "x64\Symbols"
            if (Test-Path $symAlt) { $symDst = $symAlt }
        }
        New-Item -ItemType Directory -Path $symDst -Force | Out-Null
        Copy-Item (Join-Path $root "illustrator\simbolos\*.ai") $symDst -Force
        Write-Host "[OK] Simbolos copiados en $symDst"
    }
} else {
    Write-Warning "No se detecto configuracion de Adobe Illustrator en AppData."
}

# 4. Scripts .jsx de Illustrator (requiere Administrador)
$id = [Security.Principal.WindowsIdentity]::GetCurrent()
$isAdmin = ([Security.Principal.WindowsPrincipal] $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$jsxDirs = Get-ChildItem "C:\Program Files\Adobe\Adobe Illustrator *\Presets\*\Secuencias de comandos",
                         "C:\Program Files\Adobe\Adobe Illustrator *\Presets\*\Scripts" -Directory -ErrorAction SilentlyContinue |
           Sort-Object FullName -Descending
if ($jsxDirs) {
    $jsxDst = $jsxDirs[0].FullName
    if ($isAdmin) {
        Copy-Item (Join-Path $root "illustrator\scripts\*.jsx") $jsxDst -Force
        Write-Host "[OK] Scripts .jsx instalados en $jsxDst"
    } else {
        Write-Warning "Para instalar los .jsx en $jsxDst, ejecuta este script como Administrador."
    }
} else {
    Write-Warning "No se detecto Adobe Illustrator en C:\Program Files\Adobe."
}

Write-Host "`nInstalacion completada. Abre Neovim y ejecuta :PackerSync si es una PC nueva."