<#
.SYNOPSIS
Test if an external monitor is currently active in Hyprland

.DESCRIPTION
Checks if any external (non-internal) display is currently enabled and not in FALLBACK state.
Used for monitor auto-disable workflows.

.OUTPUTS
System.Boolean - $true if external monitor is active, $false otherwise

.EXAMPLE
if (Test-HyprExternalMonitorActive) {
    Write-Host "External monitor is connected and active"
}
#>
function Test-HyprExternalMonitorActive {
    [CmdletBinding()]
    param()

    try {
        $monitors = hyprctl monitors all -j | ConvertFrom-Json

        foreach ($monitor in $monitors) {
            if (
                $monitor.name -notmatch '^(eDP|LVDS|DSI)-' -and
                $monitor.name -ne 'FALLBACK' -and
                $monitor.disabled -eq $false
            ) {
                return $true
            }
        }

        return $false
    }
    catch {
        Write-Error "Failed to test external monitor status: $_"
        return $false
    }
}
