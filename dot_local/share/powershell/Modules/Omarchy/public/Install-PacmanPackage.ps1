<#
.SYNOPSIS
Install pacman packages

.DESCRIPTION
Installs one or more pacman packages that are not already installed.
Skips packages that are already present. Uses sudo for non-root users.

.PARAMETER Name
One or more package names to install

.PARAMETER WhatIf
Show what would be installed without actually installing

.PARAMETER Confirm
Prompt before installing packages

.EXAMPLE
Install-PacmanPackage 'vim' 'git'

Install-PacmanPackage 'htop' -Confirm
#>
function Install-PacmanPackage {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromRemainingArguments)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Name
    )

    # Find missing packages
    $missing = [System.Collections.Generic.List[string]]::new()

    foreach ($pkg in $Name) {
        pacman -Q -- $pkg *> $null

        if ($LASTEXITCODE -ne 0) {
            $missing.Add($pkg)
        }
    }

    if ($missing.Count -eq 0) {
        Write-Verbose "All packages are already installed"
        return
    }

    # Build install command
    $isRoot = [Environment]::UserName -eq 'root'

    if ($isRoot) {
        $command = 'pacman'
        $arguments = @('-S', '--noconfirm', '--needed', '--') + $missing.ToArray()
    }
    else {
        $command = 'sudo'
        $arguments = @('pacman', '-S', '--noconfirm', '--needed', '--') + $missing.ToArray()
    }

    if ($PSCmdlet.ShouldProcess(
        ($missing -join ', '),
        'Install pacman packages'
    )) {
        try {
            & $command @arguments

            if ($LASTEXITCODE -ne 0) {
                throw "pacman installation failed with exit code $LASTEXITCODE"
            }

            # Verify installation
            foreach ($pkg in $missing) {
                pacman -Q -- $pkg *> $null

                if ($LASTEXITCODE -ne 0) {
                    Write-Error "Package '$pkg' did not install successfully"
                }
            }

            Write-Verbose "Installed $($missing.Count) package(s)"
        }
        catch {
            Write-Error "Failed to install packages: $_"
        }
    }
}
