<#
  Compila la tesina a PDF y, opcionalmente, vigila los archivos para
  recompilar automáticamente cuando haya cambios.

  Uso:
    .\build.ps1                 # compila main.pdf
    .\build.ps1 -Open           # compila y abre el PDF
    .\build.ps1 -Watch -Open    # compila, abre y recompila al guardar cambios
#>
param(
    [switch]$Watch,
    [switch]$Open,
    [string]$Root = 'main.tex'
)

$ErrorActionPreference = 'Stop'

$bin = Join-Path $env:LOCALAPPDATA 'Programs\MiKTeX\miktex\bin\x64'
if (-not (Test-Path (Join-Path $bin 'pdflatex.exe'))) {
    throw "No se encontró MiKTeX en $bin"
}
$env:PATH = "$bin;$env:PATH"

$rootFile = Join-Path $PSScriptRoot $Root
$pdf = Join-Path $PSScriptRoot ([IO.Path]::GetFileNameWithoutExtension($Root) + '.pdf')
$opened = $false

function Invoke-Step {
    param([string]$Exe, [string[]]$Arguments)

    # MiKTeX escribe avisos en stderr; no deben tratarse como errores de PowerShell.
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = & (Join-Path $bin $Exe) @Arguments 2>&1
        $code = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previous
    }

    # MiKTeX devuelve código 1 solo por el recordatorio "no ha comprobado actualizaciones",
    # aunque la compilación haya terminado correctamente. No lo tratamos como error.
    if ($code -ne 0) {
        $salida = ($output | ForEach-Object { $_.ToString() }) -join [Environment]::NewLine
        if ($salida -match 'So far, you have not checked for MiKTeX updates' -and
            $salida -notmatch '(?m)^!|Fatal error|Emergency stop') {
            $code = 0
        }
    }

    if ($code -ne 0) {
        Write-Host (($output | Select-Object -Last 40) -join [Environment]::NewLine) -ForegroundColor Red
        return $false
    }
    return $true
}

function Build-Pdf {
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Compilando $Root ..." -ForegroundColor Cyan

    $steps = @(
        @{ Exe = 'pdflatex.exe'; Args = @('-synctex=1', '-interaction=nonstopmode', '-file-line-error', $rootFile) },
        @{ Exe = 'biber.exe';    Args = @([IO.Path]::GetFileNameWithoutExtension($Root)) },
        @{ Exe = 'pdflatex.exe'; Args = @('-synctex=1', '-interaction=nonstopmode', '-file-line-error', $rootFile) },
        @{ Exe = 'pdflatex.exe'; Args = @('-synctex=1', '-interaction=nonstopmode', '-file-line-error', $rootFile) }
    )

    foreach ($step in $steps) {
        if (-not (Invoke-Step -Exe $step.Exe -Arguments $step.Args)) {
            Write-Host 'Compilación fallida. Revisa los errores mostrados.' -ForegroundColor Red
            return $false
        }
    }

    if (-not (Test-Path $pdf)) {
        Write-Host "No se generó $pdf" -ForegroundColor Red
        return $false
    }

    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] PDF actualizado: $pdf" -ForegroundColor Green
    return $true
}

function Get-Sources {
    Get-ChildItem -Path $PSScriptRoot -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Extension -in @('.tex', '.bib', '.png', '.jpg', '.jpeg', '.pdf') -and
            $_.FullName -notmatch '\\(\.git|\.vscode|\.tools)\\' -and
            $_.Name -ne 'main.pdf'
        }
}

if (-not (Build-Pdf)) { exit 1 }

if ($Open) {
    Start-Process -FilePath $pdf
    $opened = $true
}

if (-not $Watch) { exit 0 }

Write-Host 'Vigilando cambios en .tex, .bib e imágenes. Ctrl+C para salir.' -ForegroundColor Yellow
$lastBuild = Get-Date

while ($true) {
    Start-Sleep -Milliseconds 1500

    $changed = Get-Sources | Where-Object { $_.LastWriteTime -gt $lastBuild } | Select-Object -First 1
    if (-not $changed) { continue }

    Write-Host "Cambio detectado: $($changed.Name). Recompilando..." -ForegroundColor Yellow
    Start-Sleep -Milliseconds 800

    if (Build-Pdf) {
        $lastBuild = Get-Date
        if ($Open -and -not $opened) {
            Start-Process -FilePath $pdf
            $opened = $true
        }
    }
    else {
        $lastBuild = Get-Date
    }
}
