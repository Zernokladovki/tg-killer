$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $here

function Find-Python312 {
    foreach ($c in @((Join-Path $env:LOCALAPPDATA "Programs\Python\Python312\python.exe"), "C:\Python312\python.exe")) {
        if ($c -and (Test-Path $c)) { return $c }
    }
    if (Get-Command py -ErrorAction SilentlyContinue) {
        $out = & py -3.12 -c "import sys; print(sys.executable)" 2>$null
        if ($LASTEXITCODE -eq 0 -and $out) { return ($out | Select-Object -First 1).Trim() }
    }
    if (Get-Command python -ErrorAction SilentlyContinue) {
        $out = & python -c "import sys; print(sys.executable if sys.version_info[:2] == (3, 12) else '')" 2>$null
        if ($out) { return $out.Trim() }
    }
    return $null
}

$py = Find-Python312
if (-not $py) {
    Write-Host "[!] Python 3.12 not found. Install https://www.python.org/downloads/" -ForegroundColor Red
    exit 1
}
Write-Host "[*] Python: $py"

$venv = Join-Path $here ".venv"
if (-not (Test-Path (Join-Path $venv "Scripts\python.exe"))) {
    Write-Host "[*] creating .venv"
    & $py -m venv $venv
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

$vpy = Join-Path $venv "Scripts\python.exe"
Write-Host "[*] installing requirements"
& $vpy -m pip install --upgrade pip --quiet
& $vpy -m pip install -r (Join-Path $here "requirements.txt")
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "[*] self-test"
& $vpy (Join-Path $here "killer.py") --selftest
if ($LASTEXITCODE -ne 0) {
    Write-Host "[!] self-test failed" -ForegroundColor Red
    exit $LASTEXITCODE
}
Write-Host "[+] ready: .\run.bat +79991234567 --dry-run" -ForegroundColor Green
