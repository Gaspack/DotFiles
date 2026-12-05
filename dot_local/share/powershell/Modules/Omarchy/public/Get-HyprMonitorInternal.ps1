<#
.SYNOPSIS
Get the internal (laptop) display name from Hyprland

.DESCRIPTION
Queries Hyprland monitors and returns the name of the built-in laptop display (eDP, LVDS, or DSI).
Works even if the display is currently disabled.

.OUTPUTS
System.String - The monitor name, or $null if not found

.EXAMPLE
$internal = Get-HyprMonitorInternal
Write-Host "Laptop display: $internal"
#>
function Get-HyprMonitorInternal {
    [CmdletBinding()]
    param()

    try {
        $monitors = hyprctl monitors all -j | ConvertFrom-Json
        
        $internal = $monitors |
            Where-Object { $_.name -match '^(eDP|LVDS|DSI)-' } |
            Select-Object -First 1 -ExpandProperty name

        return $internal
    }
    catch {
        Write-Error "Failed to retrieve internal monitor: $_"
        return $null
    }
}
