# CloudTools installer for Windows (x64 and ARM64): uv (if missing) + the CloudTools manager from the release
# index, then the GUI. Messages are ASCII only: PowerShell 5 decodes scripts downloaded with irm without UTF-8.
#
#   powershell -ExecutionPolicy Bypass -c "irm https://dksecurity-pl.github.io/cloudtools-releases/install.ps1 | iex"
#
# Variables: CLOUDTOOLS_INDEX (index mirror), CLOUDTOOLS_VERSION (exact version), CLOUDTOOLS_NO_GUI=1 (no GUI).
$ErrorActionPreference = "Stop"

$Index = if ($env:CLOUDTOOLS_INDEX) { $env:CLOUDTOOLS_INDEX } else { "https://dksecurity-pl.github.io/cloudtools-releases/simple/" }
$Spec = if ($env:CLOUDTOOLS_VERSION) { "cloudtools==$($env:CLOUDTOOLS_VERSION)" } else { "cloudtools" }

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    Write-Host "==> installing uv / instalacja uv"
    powershell -ExecutionPolicy Bypass -c "irm https://astral.sh/uv/install.ps1 | iex"
    $env:Path = "$env:USERPROFILE\.local\bin;$env:Path"
}

# A running CloudTools (GUI, CLI) locks its files and Windows refuses to replace them.
$ToolDir = Join-Path (& uv tool dir) "cloudtools"
$Running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($ToolDir, [StringComparison]::OrdinalIgnoreCase) }
if ($Running) {
    Write-Host "==> closing the running CloudTools / zamykanie uruchomionego CloudTools ($($Running.Count))"
    $Running | Stop-Process -Force
    Start-Sleep -Seconds 2
}

$ErrorActionPreference = "Continue"
Write-Host "==> installing CloudTools / instalacja CloudTools ($Spec)"
# Own index first: CloudTools packages always come from it (protection against name substitution on PyPI).
uv tool install --force --python 3.12 --index $Index $Spec
if ($LASTEXITCODE -ne 0) {
    Write-Host "==> retrying after removing the previous installation / ponowna proba po usunieciu poprzedniej instalacji"
    uv tool uninstall cloudtools 2>$null | Out-Null
    uv tool install --python 3.12 --index $Index $Spec
}
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: CloudTools was not installed. Close all CloudTools windows and run this command again." -ForegroundColor Red
    Write-Host "BLAD: CloudTools nie zostal zainstalowany. Zamknij wszystkie okna CloudTools i uruchom polecenie ponownie." -ForegroundColor Red
    return
}
uv tool update-shell | Out-Null

cloudtools version
if ($env:CLOUDTOOLS_NO_GUI -ne "1") {
    Write-Host "==> starting the GUI / uruchamianie GUI (Ctrl+C = stop)"
    cloudtools gui
}
