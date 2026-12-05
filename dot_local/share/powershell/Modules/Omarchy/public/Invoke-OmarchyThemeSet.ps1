<#
.SYNOPSIS
Set the Omarchy theme

.DESCRIPTION
Applies a theme using the Omarchy theme system.
Theme name should be one of the available Omarchy themes (e.g., 'catppuccin', 'dracula').

.PARAMETER ThemeName
The name of the theme to apply

.EXAMPLE
Invoke-OmarchyThemeSet 'catppuccin'

Invoke-OmarchyThemeSet 'dracula'
#>
function Invoke-OmarchyThemeSet {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$ThemeName
    )

    if ($PSCmdlet.ShouldProcess($ThemeName, 'Set Omarchy theme')) {
        try {
            & omarchy theme set $ThemeName 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Verbose "Theme set to: $ThemeName"
                return $true
            }
            else {
                Write-Error "Failed to set theme: exit code $LASTEXITCODE"
                return $false
            }
        }
        catch {
            Write-Error "Failed to set Omarchy theme: $_"
            return $false
        }
    }

    return $false
}
