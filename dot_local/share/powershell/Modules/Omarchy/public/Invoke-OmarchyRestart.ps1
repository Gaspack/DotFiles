<#
.SYNOPSIS
Restart an Omarchy service or component

.DESCRIPTION
Restarts a specified Omarchy service or component (e.g., shell, terminal, etc.).

.PARAMETER Component
The component to restart (shell, terminal, hyprland, etc.)

.EXAMPLE
Invoke-OmarchyRestart 'shell'

Invoke-OmarchyRestart 'terminal'
#>
function Invoke-OmarchyRestart {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Component
    )

    try {
        & omarchy restart $Component 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Verbose "Restarted $Component"
            return $true
        }
        else {
            Write-Error "Failed to restart $Component : exit code $LASTEXITCODE"
            return $false
        }
    }
    catch {
        Write-Error "Failed to restart $Component : $_"
        return $false
    }
}
