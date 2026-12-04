$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$gamePath = Join-Path $root "smw.exe"
$serverPath = Join-Path $root "smw-server.exe"
$steamDll = Join-Path $root "steam_api64.dll"
$appIdPath = Join-Path $root "steam_appid.txt"

foreach ($path in @($gamePath, $serverPath, $steamDll)) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Required file is missing: $path"
    }
}

# Valve's Spacewar development AppID. This file must sit beside smw.exe.
Set-Content -LiteralPath $appIdPath -Value "480" -NoNewline -Encoding ascii

if (-not (Get-Process -Name "steam" -ErrorAction SilentlyContinue)) {
    Write-Warning "Steam does not appear to be running. Start Steam and sign in first."
}

Write-Host "Starting the local lobby server..."
$server = Start-Process -FilePath $serverPath -WorkingDirectory $root -PassThru
Start-Sleep -Seconds 2
if ($server.HasExited) {
    throw "smw-server.exe exited immediately. Check its console output."
}

$oldLocalTest = $env:SMW_LOCAL_STEAM_TEST
$oldPlayerName = $env:SMW_PLAYER_NAME

try {
    $env:SMW_LOCAL_STEAM_TEST = "1"

    Write-Host "Starting game instance 1 (Player One)..."
    $env:SMW_PLAYER_NAME = "Player One"
    $clientOne = Start-Process -FilePath $gamePath -WorkingDirectory $root -PassThru

    Start-Sleep -Seconds 3

    Write-Host "Starting game instance 2 (Player Two)..."
    $env:SMW_PLAYER_NAME = "Player Two"
    $clientTwo = Start-Process -FilePath $gamePath -WorkingDirectory $root -PassThru
}
finally {
    if ($null -eq $oldLocalTest) {
        Remove-Item Env:SMW_LOCAL_STEAM_TEST -ErrorAction SilentlyContinue
    }
    else {
        $env:SMW_LOCAL_STEAM_TEST = $oldLocalTest
    }

    if ($null -eq $oldPlayerName) {
        Remove-Item Env:SMW_PLAYER_NAME -ErrorAction SilentlyContinue
    }
    else {
        $env:SMW_PLAYER_NAME = $oldPlayerName
    }
}

Write-Host ""
Write-Host "Both clients were launched with Steam AppID 480."
Write-Host "In both games, select Multiplayer and connect to 127.0.0.1."
Write-Host "Create a room in one client, then join it from the other."
Write-Host "The Steam transport detects the shared SteamID and uses its local Steam socket."
Write-Host "Close the server console when you finish testing."
