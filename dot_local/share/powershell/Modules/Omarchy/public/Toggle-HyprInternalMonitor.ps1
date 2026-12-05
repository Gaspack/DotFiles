<#
.SYNOPSIS
Toggle the internal (laptop) display state

.DESCRIPTION
Toggles the internal display between enabled and disabled states.
If currently disabled, enables it.
If currently enabled, disables it (if external monitor is active).

.EXAMPLE
Toggle-HyprInternalMonitor
Write-Host "Internal monitor state toggled"
#>
function Toggle-HyprInternalMonitor {
    [CmdletBinding()]
    param()

    $toggleDir = Join-Path $HOME '.local/state/omarchy/toggles/hypr'
    $disableFlag = Join-Path $toggleDir 'internal-monitor-external-active-disable.lua'

    if (Test-Path $disableFlag) {
        Enable-HyprInternalMonitor
    }
    else {
        $null = Disable-HyprInternalMonitor
    }
}
