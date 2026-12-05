<#
.SYNOPSIS
Get external monitors connected to the system

.DESCRIPTION
Queries Hyprland for all active external (non-internal, non-FALLBACK) monitors.
Returns a list of monitor names that are currently enabled.

.OUTPUTS
System.String[] - Array of external monitor names

.EXAMPLE
$external = Get-HyprMonitorExternal
$external | ForEach-Object { Write-Host "External: $_" }
#>
function Get-HyprMonitorExternal {
    [CmdletBinding()]
    param()

    try {
        $monitors = hyprctl monitors all -j | ConvertFrom-Json
        
        $external = $monitors |
            Where-Object {
                $_.name -notmatch '^(eDP|LVDS|DSI)-' -and
                $_.name -ne 'FALLBACK' -and
                $_.disabled -eq $false
            } |
            Select-Object -ExpandProperty name

        return @($external) # Ensure array even if single result
    }
    catch {
        Write-Error "Failed to retrieve external monitors: $_"
        return @()
    }
}
