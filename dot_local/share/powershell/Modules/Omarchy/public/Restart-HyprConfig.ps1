<#
.SYNOPSIS
Restart the Hyprland configuration

.DESCRIPTION
Reloads Hyprland configuration from both inside and outside the session.
When called outside a Hyprland session, explicitly targets instance 0.
Silently succeeds if Hyprland is not running.

.EXAMPLE
Restart-HyprConfig
Write-Host "Hyprland config reloaded"
#>
function Restart-HyprConfig {
    [CmdletBinding()]
    param()

    $hyprctlArgs = @()

    # Outside the session, explicitly target instance 0
    if ([string]::IsNullOrWhiteSpace($env:HYPRLAND_INSTANCE_SIGNATURE)) {
        $hyprctlArgs = @('--instance', '0')
    }

    # Ignore errors if Hyprland is not running
    try {
        & hyprctl @hyprctlArgs reload *> $null
    }
    catch {
        # Nothing to reload, this is not a failure
    }
}
