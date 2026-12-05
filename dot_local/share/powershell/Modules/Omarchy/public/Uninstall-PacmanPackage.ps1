<#
.SYNOPSIS
Uninstall pacman packages

.DESCRIPTION
Uninstalls one or more pacman packages.
Uses sudo for non-root users.

.PARAMETER Name
One or more package names to uninstall

.PARAMETER RemoveDependencies
Also remove dependencies that are no longer needed

.PARAMETER WhatIf
Show what would be uninstalled without actually removing

.PARAMETER Confirm
Prompt before uninstalling packages

.EXAMPLE
Uninstall-PacmanPackage 'vim'

Uninstall-PacmanPackage 'vim', 'git' -RemoveDependencies -Confirm
#>
function Uninstall-PacmanPackage {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromRemainingArguments)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Name,

        [Parameter()]
        [switch]$RemoveDependencies
    )

    # Verify packages exist
    $existing = [System.Collections.Generic.List[string]]::new()

    foreach ($pkg in $Name) {
        pacman -Q -- $pkg *> $null

        if ($LASTEXITCODE -eq 0) {
            $existing.Add($pkg)
        }
        else {
            Write-Warning "Package '$pkg' is not installed"
        }
    }

    if ($existing.Count -eq 0) {
        Write-Verbose "No packages to uninstall"
        return
    }

    # Build uninstall command
    $isRoot = [Environment]::UserName -eq 'root'
    $arguments = @('-R', '--noconfirm', '--')

    if ($RemoveDependencies) {
        $arguments = @('-Rs', '--noconfirm', '--')
    }

    $arguments += $existing.ToArray()

    if ($isRoot) {
        $command = 'pacman'
    }
    else {
        $command = 'sudo'
        $arguments = @('pacman') + $arguments
    }

    if ($PSCmdlet.ShouldProcess(
        ($existing -join ', '),
        "Uninstall pacman packages $(if ($RemoveDependencies) {'and their dependencies'})"
    )) {
        try {
            & $command @arguments

            if ($LASTEXITCODE -ne 0) {
                throw "pacman uninstall failed with exit code $LASTEXITCODE"
            }

            Write-Verbose "Uninstalled $($existing.Count) package(s)"
        }
        catch {
            Write-Error "Failed to uninstall packages: $_"
        }
    }
}
