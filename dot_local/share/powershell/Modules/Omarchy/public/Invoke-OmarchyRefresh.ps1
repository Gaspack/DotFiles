<#
.SYNOPSIS
Refresh an Omarchy component configuration

.DESCRIPTION
Resets a specified Omarchy component to its default configuration.
Creates an automatic backup before refreshing.
Supported components: 'shell', 'hyprland', 'config'

.PARAMETER Component
The component to refresh (shell, hyprland, config, etc.)

.PARAMETER ConfigFile
For 'config' component, the config file path relative to ~/.config/

.PARAMETER Force
Skip confirmation prompt

.EXAMPLE
Invoke-OmarchyRefresh 'shell'

Invoke-OmarchyRefresh 'config' -ConfigFile 'hypr/hyprland.lua'

Invoke-OmarchyRefresh 'hyprland' -Force
#>
function Invoke-OmarchyRefresh {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateSet('shell', 'hyprland', 'config', IgnoreCase = $true)]
        [string]$Component,

        [Parameter(Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$ConfigFile,

        [Parameter()]
        [switch]$Force
    )

    $shouldContinue = $Force -or $PSCmdlet.ShouldContinue(
        "This will reset $Component to defaults and create a backup.",
        "Refresh Omarchy $Component"
    )

    if ($shouldContinue) {
        try {
            if ($Component -eq 'config' -and $ConfigFile) {
                & omarchy refresh config $ConfigFile 2>&1
            }
            else {
                & omarchy refresh $Component 2>&1
            }
            
            if ($LASTEXITCODE -eq 0) {
                Write-Verbose "Refreshed $Component"
                return $true
            }
            else {
                Write-Error "Failed to refresh $Component : exit code $LASTEXITCODE"
                return $false
            }
        }
        catch {
            Write-Error "Failed to refresh $Component : $_"
            return $false
        }
    }

    return $false
}
