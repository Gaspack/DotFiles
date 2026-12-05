<#
.SYNOPSIS
Synchronize internal monitor state based on external monitor presence

.DESCRIPTION
Automatically disables the internal monitor when an external monitor is detected,
and re-enables it when the external monitor is removed.
Uses file locking to prevent concurrent operations.

.EXAMPLE
Sync-HyprExternalMonitorState
Write-Host "Monitor state synchronized"
#>
function Sync-HyprExternalMonitorState {
    [CmdletBinding()]
    param()

    $runtimeDir = if ($env:XDG_RUNTIME_DIR) { $env:XDG_RUNTIME_DIR } else { '/tmp' }
    $lock = Join-Path $runtimeDir 'omarchy-auto-disable-internal.lock'

    $lockStream = $null

    try {
        # Attempt an exclusive lock
        $lockStream = [System.IO.File]::Open(
            $lock,
            [System.IO.FileMode]::OpenOrCreate,
            [System.IO.FileAccess]::ReadWrite,
            [System.IO.FileShare]::None
        )

        if (Test-HyprExternalMonitorActive) {
            $null = Disable-HyprInternalMonitor
        }
        else {
            Enable-HyprInternalMonitor
        }

        Write-Verbose "Monitor state synchronized"
    }
    catch [System.IO.IOException] {
        Write-Verbose "Another monitor sync instance is already running"
        return
    }
    catch {
        Write-Error "Failed to synchronize monitor state: $_"
    }
    finally {
        if ($lockStream) {
            $lockStream.Dispose()
        }
    }
}
