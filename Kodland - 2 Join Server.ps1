param(
    [string]$Address
)

$ErrorActionPreference = 'Stop'

function Resolve-KodlandDataDir {
    if ($env:KODLAND_DATA_DIR -and (Test-Path -LiteralPath $env:KODLAND_DATA_DIR -PathType Container)) {
        return $env:KODLAND_DATA_DIR
    }

    # Prefer portable join-template.txt alongside the scripts if present.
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

    return $PSScriptRoot
}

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

function Resolve-WorkingDirectory {
    param(
        [string[]]$Tokens,
        [string]$DataDir
    )

    for ($i = 0; $i -lt ($Tokens.Count - 1); $i++) {
        if ($Tokens[$i] -eq '--gameDir') {
            $candidate = $Tokens[$i + 1]
            if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Container)) {
                return $candidate
            }
        }
    }

    $defaultInstance = Join-Path $DataDir 'instances\kodland-course-default'
    if (Test-Path -LiteralPath $defaultInstance -PathType Container) {
        return $defaultInstance
    }

    $instancesRoot = Join-Path $DataDir 'instances'
    if (Test-Path -LiteralPath $instancesRoot -PathType Container) {
        $firstInstance = Get-ChildItem -LiteralPath $instancesRoot -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($firstInstance) {
            return $firstInstance.FullName
        }
    }

    if (Test-Path -LiteralPath $DataDir -PathType Container) {
        return $DataDir
    }
    return $PSScriptRoot
}

$data     = Resolve-KodlandDataDir
$template = Join-Path $data 'join-template.txt'
$addrFile = Join-Path $data 'join-address.txt'

if (-not (Test-Path -LiteralPath $template -PathType Leaf)) {
    Write-Host 'No captured game command found.'
    Write-Host "Checked: $template"
    Write-Host '1. Open the normal Kodland launcher and press Play.'
    Write-Host '2. Wait until the game is open (a world is fine).'
    Write-Host '3. Run "Kodland - 1 Capture Game Command" while it is still open.'
    Write-Host '4. Run this script again.'
    Read-Host 'Press Enter to close'
    exit 1
}

if (-not $Address) {
    $default = ''
    if (Test-Path -LiteralPath $addrFile -PathType Leaf) {
        $default = (Get-Content -LiteralPath $addrFile -Raw).Trim()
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

$addrDir = Split-Path -Parent $addrFile
if ($addrDir -and -not (Test-Path -LiteralPath $addrDir -PathType Container)) {
    New-Item -ItemType Directory -Path $addrDir -Force | Out-Null
}
[System.IO.File]::WriteAllText($addrFile, $Address, (New-Object System.Text.UTF8Encoding($false)))

$cmd = (Get-Content -LiteralPath $template -Raw).Trim()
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
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) {
    Write-Host "Captured Java executable not found: $exe"
    Write-Host 'Re-run "Kodland - 1 Capture Game Command" on this PC to refresh paths.'
    Read-Host 'Press Enter to close'
    exit 1
}

$instance = Resolve-WorkingDirectory -Tokens $tokens -DataDir $data
$rest = if ($tokens.Count -gt 1) { $tokens[1..($tokens.Count - 1)] } else { @() }
$safeArgs = @($rest | ForEach-Object { Protect-Arg $_ })

$proc = Start-Process -FilePath $exe -ArgumentList $safeArgs -WorkingDirectory $instance -PassThru
Write-Host "Launching Minecraft (PID $($proc.Id)) and joining $Address ..."
Start-Sleep -Seconds 2
