
# Auto-disable laptop display when external monitor is connected
# Re-enable when external monitor is disconnected (regardless of lid state)

$ErrorActionPreference = "Stop"

# Paths
$RuntimeDir = if ($env:XDG_RUNTIME_DIR) {
    $env:XDG_RUNTIME_DIR
} else {
    "/tmp"
}

$Socket = Join-Path $RuntimeDir "hypr/$($env:HYPRLAND_INSTANCE_SIGNATURE)/.socket2.sock"
$Lock = Join-Path $RuntimeDir "omarchy-auto-disable-internal.lock"

function Disable-HyprLaptopMonitor {
    $TogglesDir = Join-Path $HOME ".local/state/omarchy/toggles/hypr"
$DisableFlag = Join-Path $TogglesDir "internal-monitor-external-active-disable.lua"

    if (!(Test-Path $TogglesDir)) {
        New-Item -ItemType Directory -Path $TogglesDir -Force | Out-Null
    }
$LaptopMonitor = (hyprctl monitors all -j | ConvertFrom-Json) |
    Where-Object { $_.name -match '^(eDP|LVDS|DSI)-' } |
    Select-Object -First 1 -ExpandProperty name
    $Config = "hl.monitor({ output = `"$LaptopMonitor `", disabled = true })"

    $CurrentConfig = if (Test-Path $DisableFlag) {
        Get-Content -Path $DisableFlag -Raw
    } else {
        $null
    }

        Set-Content -Path $DisableFlag -Value $Config
        Restart-HyprConfig
    
}

function Test-HyprExternalMonitorActive {
    try {
        $Monitors = hyprctl monitors all -j | ConvertFrom-Json

        foreach ($Monitor in $Monitors) {
            if (
                $Monitor.name -notmatch '^(eDP|LVDS|DSI)-' -and
                $Monitor.name -ne 'FALLBACK' -and
                $Monitor.disabled -eq $false
            ) {
                return $true
            }
        }

        return $false
    }
    catch {
        return $false
    }
}

function Restart-HyprConfig {
    # Reload Hyprland configuration from inside or outside the session.

    $HyprctlArgs = @()

    # Outside the session, explicitly target instance 0.
    if ([string]::IsNullOrWhiteSpace($env:HYPRLAND_INSTANCE_SIGNATURE)) {
        $HyprctlArgs = @("--instance", "0")
    }

    # Ignore errors if Hyprland is not running.
    try {
        & hyprctl @HyprctlArgs reload *> $null
    }
    catch {
        # Nothing to reload.
    }
}
function Enable-HyprLaptopMonitor {
        $TogglesDir = Join-Path $HOME ".local/state/omarchy/toggles/hypr"
$DisableFlag = Join-Path $TogglesDir "internal-monitor-external-active-disable.lua"

    if (Test-Path $DisableFlag) {
        Remove-Item -Path $DisableFlag -Force
        Restart-HyprConfig
    }
}

function Sync-ExternalMonitorState {
    # Open lock file and attempt an exclusive lock
    $LockStream = $null

    try {
        $LockStream = [System.IO.File]::Open(
            $Lock,
            [System.IO.FileMode]::OpenOrCreate,
            [System.IO.FileAccess]::ReadWrite,
            [System.IO.FileShare]::None
        )

        if (omarchy-hyprland-monitor-external-active) {
            Disable-Internal
        }
        else {
            Enable-Internal
        }
    }
    catch [System.IO.IOException] {
        # Another instance is already running
        return
    }
    finally {
        if ($LockStream) {
            $LockStream.Dispose()
        }
    }
}


function Get-PacmanPackage {
    [CmdletBinding()]
    param(
        [Parameter()]
        [switch]$AsJson,

        [Parameter()]
        [string]$Depth = 2
    )

    begin {
        $installed = @{}
    }

    process {
                pacman -Q | ForEach-Object {
            if ($_ -match '^(\S+)\s+(\S+)$') {
                $installed[$matches[1]] = $matches[2]
            }
        }

        if ($LASTEXITCODE -ne 0) {
            throw "Failed to retrieve pacman packages."
        }
    }

    end {


        if ($AsJson) {
            $installed | ConvertTo-Json -Depth $Depth
        }
        else {
            $installed
        }
    }
}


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

    # Install missing packages
    if ($missing.Count -gt 0) {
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
            & $command @arguments

            if ($LASTEXITCODE -ne 0) {
                throw "pacman installation failed with exit code $LASTEXITCODE"
            }
        }
    }

    # Secondary verification
    foreach ($pkg in $Name) {
        pacman -Q -- $pkg *> $null

        if ($LASTEXITCODE -ne 0) {
            Write-Error "Package '$pkg' did not install."
            return
        }
    }
}


function Get-PacmanPackageInfo {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [string[]]$Name
    )

    process {
        foreach ($pkg in $Name) {
            $info = [ordered]@{}

            $output = pacman -Sii -- $pkg 2>&1

            if ($LASTEXITCODE -ne 0) {
                Write-Error "Failed to retrieve information for '$pkg'."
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
    }
}




<# # Nothing required
# Initial synchronization
Sync-ExternalMonitorState

# Watch for Hyprland monitor changes using socat
$socat = Get-Command socat -ErrorAction SilentlyContinue

if (!$socat) {
    Write-Error "socat is required but was not found."
    exit 1
}

$Process = Start-Process -FilePath "socat" `
    -ArgumentList @("-U", "-", "UNIX-CONNECT:$Socket") `
    -NoNewWindow `
    -RedirectStandardOutput "pipe" `
    -PassThru

try {
    while (!$Process.HasExited) {
        $Event = $Process.StandardOutput.ReadLine()

        if ($null -eq $Event) {
            break
        }

        if ($Event -match '^monitor(added|addedv2|removed|removedv2)>>') {
            Sync-ExternalMonitorState
        }
    }
}
finally {
    if (!$Process.HasExited) {
        Stop-Process -Id $Process.Id -Force
    }
}
 #>