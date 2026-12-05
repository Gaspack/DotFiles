<#
.SYNOPSIS
Enable the internal (laptop) display in Hyprland

.DESCRIPTION
Re-enables the internal laptop display if it was previously disabled.
Attempts to wake the display and clears the internal-monitor-disable toggle.

.EXAMPLE
Enable-HyprInternalMonitor
Write-Host "Internal monitor enabled"
#>
function Enable-HyprInternalMonitor {
    [CmdletBinding()]
    param()

    $toggleDir = Join-Path $HOME '.local/state/omarchy/toggles/hypr'
    $disableFlag = Join-Path $toggleDir 'internal-monitor-external-active-disable.lua'

    if (Test-Path $disableFlag) {
        try {
            Remove-Item -Path $disableFlag -Force -ErrorAction Stop
            Restart-HyprConfig
            Write-Verbose "Internal monitor enabled"
        }
        catch {
            Write-Error "Failed to enable internal monitor: $_"
        }
    }
    else {
        Write-Verbose "Internal monitor is already enabled"
    }
}
