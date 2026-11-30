$ErrorActionPreference = 'Stop'

$data = 'C:\Users\Enis Polat\AppData\Roaming\KodlandLauncher'
$out  = Join-Path $data 'join-template.txt'

# Find the Minecraft JVM started by the Kodland launcher.
$procs = Get-CimInstance Win32_Process -Filter "Name='java.exe'" |
    Where-Object {
        $_.CommandLine -match 'KodlandLauncher' -and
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
[System.IO.File]::WriteAllText($out, $p.CommandLine, [System.Text.UTF8Encoding]::new($false))

Write-Host "Captured command line from PID $($p.ProcessId)."
Write-Host "Saved to: $out"
Write-Host 'You can now close the game and use "Kodland - 2 Join Server".'
Read-Host 'Press Enter to close'
