<#
.SYNOPSIS
Get the status of a Hyprland toggle flag

.DESCRIPTION
Checks if a Hyprland toggle flag is currently enabled by looking for the
flag file in ~/.local/state/omarchy/toggles/hypr/

.PARAMETER Name
The name of the toggle flag to check

.OUTPUTS
System.Boolean - $true if enabled, $false if disabled

.EXAMPLE
if (Get-HyprToggleStatus 'internal-monitor-disable') {
    Write-Host "Toggle is enabled"
}
#>
function Get-HyprToggleStatus {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name
    )

    $toggleDir = Join-Path $HOME '.local/state/omarchy/toggles/hypr'
    $toggleFile = Join-Path $toggleDir "$Name.lua"

    return (Test-Path $toggleFile)
}
