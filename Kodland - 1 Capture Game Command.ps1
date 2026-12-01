$ErrorActionPreference = 'Stop'

function Resolve-KodlandDataDir {
    if ($env:KODLAND_DATA_DIR -and (Test-Path -LiteralPath $env:KODLAND_DATA_DIR -PathType Container)) {
        return $env:KODLAND_DATA_DIR
    }

    # Keep in sync with scripts 2 and 3: a portable join-template.txt next to the scripts wins,
    # so a fresh capture overwrites the file those scripts will actually read.
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'join-template.txt') -PathType Leaf) {
        return $PSScriptRoot
    }

    $candidates = @()
    $appData = [Environment]::GetFolderPath('ApplicationData')
    if ($appData) { $candidates += (Join-Path $appData 'KodlandLauncher') }

    $localAppData = [Environment]::GetFolderPath('LocalApplicationData')
    if ($localAppData) { $candidates += (Join-Path $localAppData 'KodlandLauncher') }

    if ($env:USERPROFILE) {
        $candidates += (Join-Path $env:USERPROFILE 'AppData\Roaming\KodlandLauncher')
    }

    foreach ($dir in ($candidates | Select-Object -Unique)) {
        if (Test-Path -LiteralPath $dir -PathType Container) {
            return $dir
        }
    }

    return $null
}

# Find the Minecraft JVM started by the Kodland launcher (java.exe or javaw.exe).
$procs = Get-CimInstance Win32_Process -Filter "Name='java.exe' OR Name='javaw.exe'" |
    Where-Object {
        ($_.CommandLine -match 'KodlandLauncher' -or $_.CommandLine -match 'kodland-course') -and
        ($_.CommandLine -match 'KnotClient' -or $_.CommandLine -match 'minecraft' -or $_.CommandLine -match 'fabric')
    }

if (-not $procs) {
    Write-Host 'The game is not running yet.'
    Write-Host '1. Open the normal Kodland launcher and press Play.'
    Write-Host '2. Wait until you are actually inside the world.'
    Write-Host '3. Run this script again while the game is still open.'
    Read-Host 'Press Enter to close'
    exit 1
}

$p = $procs | Select-Object -First 1

$data = Resolve-KodlandDataDir
if (-not $data -and $p.CommandLine -match '([A-Za-z]:\\[^"]*?KodlandLauncher)(?:\\|")') {
    $detected = $Matches[1]
    if (Test-Path -LiteralPath $detected -PathType Container) {
        $data = $detected
    }
}
if (-not $data) {
    # Portable fallback: store alongside the scripts if KodlandLauncher is in a custom path.
    $data = $PSScriptRoot
}

$out = Join-Path $data 'join-template.txt'
$outDir = Split-Path -Parent $out
if ($outDir -and -not (Test-Path -LiteralPath $outDir -PathType Container)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

[System.IO.File]::WriteAllText($out, $p.CommandLine, [System.Text.UTF8Encoding]::new($false))

Write-Host "Captured command line from PID $($p.ProcessId)."
Write-Host "Saved to: $out"
Write-Host 'You can now close the game and use "Kodland - 2 Join Server".'
Read-Host 'Press Enter to close'
