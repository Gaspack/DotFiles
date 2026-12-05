<#
.SYNOPSIS
Get detailed information about pacman packages

.DESCRIPTION
Retrieves detailed package metadata for one or more packages including
size, dependencies, install date, and other information.

.PARAMETER Name
One or more package names to get info for

.OUTPUTS
System.Management.Automation.PSCustomObject - Package info objects

.EXAMPLE
Get-PacmanPackageInfo 'vim'

Get-PacmanPackageInfo 'git', 'vim' | Format-Table Name, Version
#>
function Get-PacmanPackageInfo {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Name
    )

    process {
        foreach ($pkg in $Name) {
            $info = [ordered]@{}

            try {
                $output = pacman -Sii -- $pkg 2>&1

                if ($LASTEXITCODE -ne 0) {
                    Write-Error "Failed to retrieve information for package '$pkg'"
                    continue
                }

                foreach ($line in $output) {
                    if ("$line" -match '^([^:]+?)\s*:\s*(.*)$') {
                        $key = $matches[1].Trim() -replace '\s+', ''
                        $value = $matches[2].Trim()
                        $info[$key] = $value
                    }
                }

                [PSCustomObject]$info
            }
            catch {
                Write-Error "Error processing package '$pkg': $_"
            }
        }
    }
}
