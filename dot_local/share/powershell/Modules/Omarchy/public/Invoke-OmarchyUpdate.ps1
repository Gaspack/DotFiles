<#
.SYNOPSIS
Update the Omarchy system

.DESCRIPTION
Performs a full system update including Omarchy packages and dependencies.
Requires elevated privileges.

.PARAMETER Force
Skip confirmation prompt

.EXAMPLE
Invoke-OmarchyUpdate

Invoke-OmarchyUpdate -Force
#>
function Invoke-OmarchyUpdate {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter()]
        [switch]$Force
    )

    $shouldContinue = $Force -or $PSCmdlet.ShouldContinue(
        "This will update your Omarchy system. This may take several minutes.",
        "Update Omarchy"
    )

    if ($shouldContinue) {
        try {
            & omarchy update 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Verbose "Omarchy update completed successfully"
                return $true
            }
            else {
                Write-Error "Omarchy update failed with exit code $LASTEXITCODE"
                return $false
            }
        }
        catch {
            Write-Error "Failed to update Omarchy: $_"
            return $false
        }
    }

    return $false
}
