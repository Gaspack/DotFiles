$TranscriptFile = Join-Path $HOME "chezmoi-installtranscript.log"

Start-Transcript -Path $TranscriptFile -Append

$OmarchyEnvironment = & /usr/bin/bash --noprofile --norc -c `
    'source /usr/share/omarchy/default/bash/env-bootstrap && printf "%s\n%s\n" "$OMARCHY_PATH" "$PATH"'

if ($LASTEXITCODE -ne 0 -or $OmarchyEnvironment.Count -lt 2) {
    Stop-Transcript
    throw "Failed to initialize the Omarchy environment."
}

$env:OMARCHY_PATH = $OmarchyEnvironment[0]
$env:PATH = $OmarchyEnvironment[1]

$RuntimeDir = "/run/user/$(& id -u)"
$env:XDG_RUNTIME_DIR = $RuntimeDir
$env:DBUS_SESSION_BUS_ADDRESS = "unix:path=$RuntimeDir/bus"

$NotificationReady = $false
for ($Attempt = 0; $Attempt -lt 40; $Attempt++) {
    if (Test-Path "$RuntimeDir/bus") {
        $BusNames = & busctl --user --no-pager list 2>$null
        if ($LASTEXITCODE -eq 0 -and ($BusNames -match 'org\.freedesktop\.Notifications')) {
            $NotificationReady = $true
            break
        }
    }
    Start-Sleep -Milliseconds 250
}

if (-not $NotificationReady) {
    Stop-Transcript
    throw "The desktop notification service did not become available."
}

try {
    & omarchy default browser brave-origin
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to set the default browser."
    }

    & omarchy default editor code
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to set the default editor."
    }

    & omarchy default terminal ghostty
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to set the default terminal."
    }
}
finally {
    Stop-Transcript
}
