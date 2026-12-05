<#
.SYNOPSIS
Invoke an Omarchy command

.DESCRIPTION
Wrapper for executing Omarchy CLI commands using the standard `omarchy` dispatcher.
Provides a PowerShell-friendly interface for Omarchy functionality.

.PARAMETER Command
The Omarchy command to invoke (e.g., 'theme set', 'refresh shell')

.PARAMETER Arguments
Additional arguments to pass to the command

.PARAMETER PassThru
Return the command output instead of printing it

.OUTPUTS
System.String or System.Boolean - Command output or success status

.EXAMPLE
Invoke-OmarchyCommand 'version'

Invoke-OmarchyCommand 'theme' 'set', 'catppuccin'

$output = Invoke-OmarchyCommand 'commands' -PassThru
#>
function Invoke-OmarchyCommand {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Command,

        [Parameter(Position = 1, ValueFromRemainingArguments)]
        [string[]]$Arguments,

        [Parameter()]
        [switch]$PassThru
    )

    try {
        $allArgs = @() + $Command + $Arguments
        
        if ($PassThru) {
            $output = & omarchy @allArgs 2>&1
            return $output
        }
        else {
            & omarchy @allArgs
            if ($LASTEXITCODE -eq 0) {
                return $true
            }
            else {
                Write-Error "Omarchy command failed with exit code $LASTEXITCODE"
                return $false
            }
        }
    }
    catch {
        Write-Error "Failed to execute Omarchy command: $_"
        return $false
    }
}
