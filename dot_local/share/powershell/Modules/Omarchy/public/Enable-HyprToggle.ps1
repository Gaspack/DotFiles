<#
.SYNOPSIS
Enable a Hyprland toggle flag

.DESCRIPTION
Enables a Hyprland toggle flag by copying it from the Omarchy defaults
to ~/.local/state/omarchy/toggles/hypr/

.PARAMETER Name
The name of the toggle flag to enable

.OUTPUTS
System.Boolean - $true if enabled successfully, $false otherwise

.EXAMPLE
Enable-HyprToggle 'internal-monitor-disable'
#>
function Enable-HyprToggle {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name
    )

    $toggleDir = Join-Path $HOME '.local/state/omarchy/toggles/hypr'
    $toggleFile = Join-Path $toggleDir "$Name.lua"
    $omarchyPath = $env:OMARCHY_PATH

    if ([string]::IsNullOrEmpty($omarchyPath)) {
        $omarchyPath = '/usr/share/omarchy'
    }

    $toggleSource = Join-Path $omarchyPath "default/hypr/toggles/$Name.lua"

    if (!(Test-Path $toggleSource)) {
        Write-Error "Toggle not found: $Name at $toggleSource"
        return $false
    }

    try {
        New-Item -ItemType Directory -Path $toggleDir -Force -ErrorAction SilentlyContinue | Out-Null
        Copy-Item -Path $toggleSource -Destination $toggleFile -Force -ErrorAction Stop
        Restart-HyprConfig
        Write-Verbose "Toggle '$Name' enabled"
        return $true
    }
    catch {
        Write-Error "Failed to enable toggle '$Name': $_"
        return $false
    }
}
