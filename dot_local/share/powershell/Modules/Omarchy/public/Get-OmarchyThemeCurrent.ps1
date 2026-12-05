<#
.SYNOPSIS
Get the currently active Omarchy theme

.DESCRIPTION
Retrieves the name of the currently applied theme using the Omarchy system.

.OUTPUTS
System.String - The current theme name

.EXAMPLE
$theme = Get-OmarchyThemeCurrent
Write-Host "Active theme: $theme"
#>
function Get-OmarchyThemeCurrent {
    [CmdletBinding()]
    param()

    try {
        # Try to read the active theme from the system
        $result = & omarchy theme current 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            return $result
        }
        else {
            Write-Error "Failed to get current theme: exit code $LASTEXITCODE"
            return $null
        }
    }
    catch {
        Write-Error "Failed to retrieve current theme: $_"
        return $null
    }
}
