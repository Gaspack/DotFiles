<#
.SYNOPSIS
Disable a Hyprland toggle flag

.DESCRIPTION
Disables a Hyprland toggle flag by removing it from
~/.local/state/omarchy/toggles/hypr/

.PARAMETER Name
The name of the toggle flag to disable

.OUTPUTS
System.Boolean - $true if disabled successfully, $false otherwise

.EXAMPLE
Disable-HyprToggle 'internal-monitor-disable'
#>
function Disable-HyprToggle {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name
    )

    $toggleDir = Join-Path $HOME '.local/state/omarchy/toggles/hypr'
    $toggleFile = Join-Path $toggleDir "$Name.lua"

    if (Test-Path $toggleFile) {
        try {
            Remove-Item -Path $toggleFile -Force -ErrorAction Stop
            Restart-HyprConfig
            Write-Verbose "Toggle '$Name' disabled"
            return $true
        }
        catch {
            Write-Error "Failed to disable toggle '$Name': $_"
            return $false
        }
    }
    else {
        Write-Verbose "Toggle '$Name' is already disabled"
        return $true
    }
}
