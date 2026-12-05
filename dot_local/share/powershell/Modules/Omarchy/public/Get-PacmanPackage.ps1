<#
.SYNOPSIS
Get installed pacman packages

.DESCRIPTION
Retrieves all installed pacman packages as a hashtable or JSON.

.PARAMETER AsJson
Return results as JSON string instead of hashtable

.PARAMETER Depth
JSON nesting depth (default: 2)

.OUTPUTS
System.Collections.Hashtable or System.String (JSON)

.EXAMPLE
$packages = Get-PacmanPackage
$packages.Count | Write-Host

$json = Get-PacmanPackage -AsJson
#>
function Get-PacmanPackage {
    [CmdletBinding()]
    param(
        [Parameter()]
        [switch]$AsJson,

        [Parameter()]
        [ValidateRange(1, 10)]
        [int]$Depth = 2
    )

    $installed = @{}

    try {
        pacman -Q | ForEach-Object {
            if ($_ -match '^(\S+)\s+(\S+)$') {
                $installed[$matches[1]] = $matches[2]
            }
        }

        if ($LASTEXITCODE -ne 0) {
            throw "pacman query failed with exit code $LASTEXITCODE"
        }

        if ($AsJson) {
            return ($installed | ConvertTo-Json -Depth $Depth)
        }
        else {
            return $installed
        }
    }
    catch {
        Write-Error "Failed to retrieve pacman packages: $_"
        return $null
    }
}
