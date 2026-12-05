<#
.SYNOPSIS
Toggle a Hyprland toggle flag on or off

.DESCRIPTION
Toggles a Hyprland toggle flag between enabled and disabled states.

.PARAMETER Name
The name of the toggle flag to toggle

.OUTPUTS
System.Boolean - $true if toggled successfully, $false otherwise

.EXAMPLE
Toggle-HyprToggle 'internal-monitor-disable'
#>
function Toggle-HyprToggle {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name
    )

    if (Get-HyprToggleStatus $Name) {
        Disable-HyprToggle $Name
    }
    else {
        Enable-HyprToggle $Name
    }
}
