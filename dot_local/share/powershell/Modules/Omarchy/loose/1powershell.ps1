$LogFile = Join-Path $HOME "chezmoi-install.log"
$TranscriptFile = Join-Path $HOME "chezmoi-installtranscript.log"

Start-Transcript -Path $TranscriptFile -Append

function Write-Log {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message
    )

    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "[Chezmoi] [$Timestamp] $Message" | Tee-Object -FilePath $LogFile -Append
}


sudo chown -R "$env:USER`:$env:USER" "$HOME/.local/share/powershell"

Write-Log "Brave Permissions"
$destination = '/etc/brave/policies/managed'
$Source = "$HOME/.config/brave/browserextensions.json"

if (Test-Path $Source) {
    # Create the folder if it doesn't exist
    if (-not (Test-Path $destination)) {
        Write-Log "Creating directory: $destination"
        sudo -A mkdir -p $destination
    }

    $Destination = "$destination/browserextensions.json"
    sudo -A ln -sfn -- "$Source" "$Destination"

    Write-Log "Linked browserextensions.json at $Destination to $Source"
} else {
    Write-Log "Warning: Source file not found at $Source, skipping Brave config symlink"
}

Stop-Transcript