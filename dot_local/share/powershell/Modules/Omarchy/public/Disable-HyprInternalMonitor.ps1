<#
.SYNOPSIS
Disable the internal (laptop) display when an external monitor is active

.DESCRIPTION
Disables the internal laptop display by creating a Lua configuration toggle,
but only if an external monitor is currently active. Prevents leaving the
system with no display.

.OUTPUTS
System.Boolean - $true if disabled successfully, $false otherwise

.EXAMPLE
if (Disable-HyprInternalMonitor) {
    Write-Host "Internal monitor disabled (external monitor active)"
}
#>
function Disable-HyprInternalMonitor {
    [CmdletBinding()]
    param()

    $toggleDir = Join-Path $HOME '.local/state/omarchy/toggles/hypr'
    $disableFlag = Join-Path $toggleDir 'internal-monitor-external-active-disable.lua'

    # Ensure toggle directory exists
    if (!(Test-Path $toggleDir)) {
        New-Item -ItemType Directory -Path $toggleDir -Force | Out-Null
    }

    # Get the internal monitor name
    $laptopMonitor = Get-HyprMonitorInternal

    if ([string]::IsNullOrEmpty($laptopMonitor)) {
        Write-Error "No internal laptop display found"
        return $false
    }

    # Validate monitor name contains only safe characters (prevent Lua injection)
    if ($laptopMonitor -notmatch '^[A-Za-z0-9._-]+$') {
        Write-Error "Unsafe monitor name: $laptopMonitor"
        return $false
    }

    # Only disable if external monitor is active
    if (!(Test-HyprExternalMonitorActive)) {
        Write-Error "Cannot disable internal monitor: no external monitor is active"
        return $false
    }

    try {
        $config = "hl.monitor({ output = `"$laptopMonitor`", disabled = true })"
        Set-Content -Path $disableFlag -Value $config -ErrorAction Stop
        Restart-HyprConfig
        Write-Verbose "Internal monitor disabled"
        return $true
    }
    catch {
        Write-Error "Failed to disable internal monitor: $_"
        return $false
    }
}
