param(
    [string]$Address
)

$ErrorActionPreference = 'Stop'

$data     = 'C:\Users\Enis Polat\AppData\Roaming\KodlandLauncher'
$template = Join-Path $data 'join-template.txt'
$addrFile = Join-Path $data 'join-address.txt'
$instance = Join-Path $data 'instances\kodland-course-default'

function Split-WindowsCommandLine {
    param([string]$Line)
    $result = New-Object System.Collections.Generic.List[string]
    $current = ''
    $inQuotes = $false
    for ($i = 0; $i -lt $Line.Length; $i++) {
        $ch = $Line[$i]
        if ($ch -eq '"') {
            if ($inQuotes -and $i + 1 -lt $Line.Length -and $Line[$i + 1] -eq '"') {
                $current += '"'
                $i++
            } else {
                $inQuotes = -not $inQuotes
            }
            continue
        }
        if (($ch -eq ' ' -or $ch -eq "`t") -and -not $inQuotes) {
            if ($current.Length -gt 0) {
                $result.Add($current)
                $current = ''
            }
            continue
        }
        $current += $ch
    }
    if ($current.Length -gt 0) { $result.Add($current) }
    return $result.ToArray()
}

function Protect-Arg {
    param([string]$Value)
    if ($Value -match '[\s"]') {
        return '"' + ($Value -replace '"', '\"') + '"'
    }
    return $Value
}

if (-not (Test-Path $template)) {
    Write-Host 'No captured game command found.'
    Write-Host '1. Open the normal Kodland launcher and press Play.'
    Write-Host '2. Wait until the game is open (a world is fine).'
    Write-Host '3. Run "Kodland - 1 Capture Game Command" while it is still open.'
    Write-Host '4. Run this script again.'
    Read-Host 'Press Enter to close'
    exit 1
}

if (-not $Address) {
    $default = ''
    if (Test-Path $addrFile) {
        $default = (Get-Content $addrFile -Raw).Trim()
    }
    $prompt = if ($default) { "Server address [$default]:" } else { 'Server address (host:port, e.g. mc.example.com:25565):' }
    $Address = (Read-Host $prompt).Trim()
    if (-not $Address -and $default) { $Address = $default }
}

if (-not $Address) {
    Write-Host 'No address entered. Nothing launched.'
    Read-Host 'Press Enter to close'
    exit 1
}
[System.IO.File]::WriteAllText($addrFile, $Address, (New-Object System.Text.UTF8Encoding($false)))

$cmd = (Get-Content $template -Raw).Trim()
$pattern = '--quickPlaySingleplayer(?:\s+"[^"]*"|\s+\S+)'

if ($cmd -match $pattern) {
    # Normal case: the launcher passed --quickPlaySingleplayer <world>; swap it.
    $newCmd = [regex]::Replace($cmd, $pattern, { param($m) '--quickPlayMultiplayer "' + $Address + '"' })
} else {
    # Main-menu fallback case: no quick-play arg was passed, so just add ours.
    $newCmd = $cmd + ' --quickPlayMultiplayer "' + $Address + '"'
}

$tokens = @(Split-WindowsCommandLine -Line $newCmd)
$exe = $tokens[0]
$rest = if ($tokens.Count -gt 1) { $tokens[1..($tokens.Count - 1)] } else { @() }
$safeArgs = @($rest | ForEach-Object { Protect-Arg $_ })

$proc = Start-Process -FilePath $exe -ArgumentList $safeArgs -WorkingDirectory $instance -PassThru
Write-Host "Launching Minecraft (PID $($proc.Id)) and joining $Address ..."
Start-Sleep -Seconds 2
