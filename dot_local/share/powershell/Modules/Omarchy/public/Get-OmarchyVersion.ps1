<#
.SYNOPSIS
Get the current Omarchy version

.DESCRIPTION
Retrieves the installed Omarchy version using the `omarchy version` command.

.OUTPUTS
System.String - The version string

.EXAMPLE
$version = Get-OmarchyVersion
Write-Host "Omarchy version: $version"
#>
function Get-OmarchyVersion {
    [CmdletBinding()]
    param()

    try {
        $version = & omarchy version 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            return $version
        }
        else {
            Write-Error "Failed to get Omarchy version: exit code $LASTEXITCODE"
            return $null
        }
    }
    catch {
        Write-Error "Failed to retrieve Omarchy version: $_"
        return $null
    }
}
