# Instalacja CloudTools na Windows: uv (jeśli go nie ma) + menedżer z indeksu wydań, potem GUI.
#
#   powershell -ExecutionPolicy Bypass -c "irm https://dksecurity-pl.github.io/cloudtools-releases/install.ps1 | iex"
#
# Zmienne: CLOUDTOOLS_INDEX (lustro indeksu), CLOUDTOOLS_VERSION (konkretna wersja), CLOUDTOOLS_NO_GUI=1 (bez GUI).
$ErrorActionPreference = "Stop"

$Index = if ($env:CLOUDTOOLS_INDEX) { $env:CLOUDTOOLS_INDEX } else { "https://dksecurity-pl.github.io/cloudtools-releases/simple/" }
$Spec = if ($env:CLOUDTOOLS_VERSION) { "cloudtools==$($env:CLOUDTOOLS_VERSION)" } else { "cloudtools" }

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    Write-Host "==> instaluję uv / installing uv"
    powershell -ExecutionPolicy Bypass -c "irm https://astral.sh/uv/install.ps1 | iex"
    $env:Path = "$env:USERPROFILE\.local\bin;$env:Path"
}

Write-Host "==> instaluję CloudTools / installing CloudTools ($Spec)"
# Własny indeks ma pierwszeństwo przed PyPI: paczki CloudTools zawsze z niego (ochrona przed podstawieniem nazwy).
uv tool install --force --python 3.12 --index $Index $Spec
uv tool update-shell | Out-Null

cloudtools version
if ($env:CLOUDTOOLS_NO_GUI -ne "1") {
    Write-Host "==> uruchamiam GUI / starting the GUI (Ctrl+C kończy / stops)"
    cloudtools gui
}
