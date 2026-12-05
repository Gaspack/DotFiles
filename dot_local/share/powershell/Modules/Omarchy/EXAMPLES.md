# Omarchy PowerShell Module - Usage Patterns & Scripts

## Module Import

Add to your PowerShell profile (`$PROFILE`) for auto-loading:

```powershell
# Add at the beginning of your $PROFILE
Import-Module Omarchy -ErrorAction SilentlyContinue

# Or explicitly for this session
Import-Module ~/.local/share/powershell/Modules/Omarchy -Force
```

## Common Patterns

### 1. Display Auto-Management Script

Automatically disable internal monitor when docked, re-enable when undocked:

```powershell
function Start-MonitorAutoDisable {
    [CmdletBinding()]
    param(
        [int]$CheckInterval = 5
    )
    
    while ($true) {
        try {
            Sync-HyprExternalMonitorState
            Write-Verbose "Monitor state synchronized"
        }
        catch {
            Write-Error "Monitor sync failed: $_"
        }
        
        Start-Sleep -Seconds $CheckInterval
    }
}

# Run in background
Start-Job -ScriptBlock { Start-MonitorAutoDisable -Verbose }
```

### 2. System Health Check

```powershell
function Test-SystemHealth {
    Write-Host "=== Omarchy System Health ===" -ForegroundColor Cyan
    
    # Version
    $version = Get-OmarchyVersion
    Write-Host "✓ Omarchy: $version"
    
    # Theme
    $theme = Get-OmarchyThemeCurrent
    Write-Host "✓ Theme: $theme"
    
    # Packages
    $pkgCount = (Get-PacmanPackage).Count
    Write-Host "✓ Installed Packages: $pkgCount"
    
    # Displays
    $internal = Get-HyprMonitorInternal
    $external = @(Get-HyprMonitorExternal).Count
    Write-Host "✓ Displays: $internal (internal) + $external (external)"
    
    Write-Host "`n✓ System appears healthy" -ForegroundColor Green
}

Test-SystemHealth
```

### 3. Conditional Display Control

```powershell
function Adjust-Displays {
    param(
        [switch]$Dock,
        [switch]$Undock
    )
    
    if ($Dock) {
        Write-Host "Docking - disabling internal monitor..."
        if (Test-HyprExternalMonitorActive) {
            Disable-HyprInternalMonitor
            Write-Host "✓ Internal monitor disabled"
        } else {
            Write-Host "⚠ No external monitor detected"
        }
    }
    
    if ($Undock) {
        Write-Host "Undocking - enabling internal monitor..."
        Enable-HyprInternalMonitor
        Write-Host "✓ Internal monitor enabled"
    }
}

# Usage
Adjust-Displays -Dock
Adjust-Displays -Undock
```

### 4. Package Management Script

```powershell
function Sync-DeveloperTools {
    [CmdletBinding()]
    param(
        [string[]]$Tools = @('git', 'vim', 'htop', 'tmux', 'fzf', 'ripgrep')
    )
    
    Write-Host "Installing development tools..." -ForegroundColor Cyan
    
    foreach ($tool in $Tools) {
        $installed = (Get-PacmanPackage).ContainsKey($tool)
        
        if ($installed) {
            Write-Host "✓ $tool (already installed)"
        } else {
            Write-Host "Installing $tool..."
            if (Install-PacmanPackage $tool) {
                Write-Host "✓ $tool installed"
            } else {
                Write-Host "✗ Failed to install $tool" -ForegroundColor Red
            }
        }
    }
}

Sync-DeveloperTools
```

### 5. Theme Rotation Script

```powershell
function Switch-Theme {
    param(
        [string]$Theme
    )
    
    $current = Get-OmarchyThemeCurrent
    
    if ($current -eq $Theme) {
        Write-Host "Already using theme: $Theme"
        return
    }
    
    Write-Host "Switching from $current to $Theme..."
    
    if (Invoke-OmarchyThemeSet $Theme) {
        Write-Host "✓ Theme changed to $Theme" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to change theme" -ForegroundColor Red
    }
}

# Usage
Switch-Theme 'catppuccin'
Switch-Theme 'dracula'
```

### 6. Backup & Restore Configuration

```powershell
function Backup-OmarchyConfig {
    param(
        [string]$BackupDir = "$HOME/.config/omarchy/backups"
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
    $backupPath = Join-Path $BackupDir $timestamp
    
    New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
    
    Copy-Item -Path "$HOME/.config/hypr" -Destination "$backupPath/" -Recurse
    Copy-Item -Path "$HOME/.config/omarchy" -Destination "$backupPath/" -Recurse
    
    Write-Host "✓ Configuration backed up to: $backupPath" -ForegroundColor Green
}

function Restore-OmarchyConfig {
    param(
        [string]$BackupPath,
        [switch]$Force
    )
    
    if (!$Force -and -not (Read-Host "Restore from $BackupPath ? (y/N)" -eq 'y')) {
        return
    }
    
    Copy-Item -Path "$BackupPath/hypr" -Destination "$HOME/.config/" -Recurse -Force
    Copy-Item -Path "$BackupPath/omarchy" -Destination "$HOME/.config/" -Recurse -Force
    
    Restart-HyprConfig
    Write-Host "✓ Configuration restored" -ForegroundColor Green
}

# Usage
Backup-OmarchyConfig
Restore-OmarchyConfig -BackupPath "$HOME/.config/omarchy/backups/2024-12-01_120000"
```

### 7. Toggle Management

```powershell
function Show-ToggleStatus {
    param(
        [string[]]$Toggles = @(
            'internal-monitor-disable',
            'display-gaps',
            'touch-typing-mode'
        )
    )
    
    Write-Host "Toggle Status:" -ForegroundColor Cyan
    
    foreach ($toggle in $Toggles) {
        $enabled = Get-HyprToggleStatus $toggle
        $status = if ($enabled) { "ON " } else { "OFF" }
        $color = if ($enabled) { "Green" } else { "Yellow" }
        Write-Host "  [$status] $toggle" -ForegroundColor $color
    }
}

Show-ToggleStatus
```

### 8. System Update with Logging

```powershell
function Update-OmarchySystem {
    param(
        [string]$LogFile = "$HOME/.config/omarchy/logs/update.log",
        [switch]$Force
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    
    Write-Host "Starting Omarchy system update..." -ForegroundColor Cyan
    "[$timestamp] Starting update" | Add-Content $LogFile
    
    try {
        $result = Invoke-OmarchyUpdate -Force:$Force
        
        if ($result) {
            "[$timestamp] Update successful" | Add-Content $LogFile
            Write-Host "✓ System updated successfully" -ForegroundColor Green
        } else {
            "[$timestamp] Update failed" | Add-Content $LogFile
            Write-Host "✗ Update failed - check logs" -ForegroundColor Red
        }
    }
    catch {
        $error_msg = "[$timestamp] Error: $_"
        $error_msg | Add-Content $LogFile
        Write-Error $error_msg
    }
}

Update-OmarchySystem
```

## Integration Examples

### PowerShell Profile Integration

Add to your `$PROFILE`:

```powershell
# Import Omarchy module
Import-Module Omarchy -ErrorAction SilentlyContinue

# Custom prompt showing display status
function prompt {
    $displays = "$(Get-HyprMonitorInternal)"
    if (Test-HyprExternalMonitorActive) {
        $displays += " + EXT"
    }
    
    Write-Host "[$displays] " -ForegroundColor Cyan -NoNewline
    "PS $($executionContext.SessionState.Path.CurrentLocation)> "
}
```

### Systemd Service / Timer

Create `~/.config/systemd/user/omarchy-monitor-sync.service`:

```ini
[Unit]
Description=Omarchy Monitor Auto-Sync
After=hyprland.service

[Service]
Type=simple
ExecStart=/usr/bin/pwsh -NoProfile -Command "Import-Module Omarchy; while ($true) { Sync-HyprExternalMonitorState; Start-Sleep -Seconds 5 }"
Restart=always
RestartSec=10

[Install]
WantedBy=graphical-session.target
```

Enable:
```bash
systemctl --user daemon-reload
systemctl --user enable --now omarchy-monitor-sync.service
```

### Scheduled Tasks

```powershell
# Create a scheduled task to sync monitors every 10 seconds
$action = New-ScheduledTaskAction -Execute "pwsh" -Argument "-NoProfile -Command 'Import-Module Omarchy; Sync-HyprExternalMonitorState'"
$trigger = New-ScheduledTaskTrigger -AtLogOn
$principal = New-ScheduledTaskPrincipal -UserID "$env:USERNAME" -LogonType Interactive
$task = New-ScheduledTask -Action $action -Trigger $trigger -Principal $principal -Description "Omarchy Monitor Sync"

Register-ScheduledTask -InputObject $task -TaskName "OmarchyMonitorSync" -Force
```

## Error Handling Patterns

### Try-Catch-Finally

```powershell
function Safe-ToggleMonitor {
    try {
        Toggle-HyprInternalMonitor
        Write-Host "✓ Monitor toggled" -ForegroundColor Green
    }
    catch {
        Write-Error "Failed to toggle monitor: $_"
    }
    finally {
        # Cleanup if needed
    }
}

Safe-ToggleMonitor
```

### Pipeline Error Handling

```powershell
# Stop on first error
'vim', 'git', 'docker' | ForEach-Object {
    if (!(Get-PacmanPackage).ContainsKey($_)) {
        Install-PacmanPackage $_
    }
} -ErrorAction Stop
```

## Performance Tips

1. **Cache package list** for multiple lookups:
   ```powershell
   $packages = Get-PacmanPackage
   if ($packages.ContainsKey('vim')) { ... }
   if ($packages.ContainsKey('git')) { ... }
   ```

2. **Use `-Verbose` for debugging**:
   ```powershell
   Enable-HyprInternalMonitor -Verbose
   ```

3. **Batch operations**:
   ```powershell
   # Better than multiple calls
   Install-PacmanPackage 'vim', 'git', 'htop'
   ```

## Debugging

Enable verbose output:
```powershell
$VerbosePreference = 'Continue'
Sync-HyprExternalMonitorState
```

Enable debug information:
```powershell
$DebugPreference = 'Continue'
Install-PacmanPackage 'test-package'
```

Trace function calls:
```powershell
Set-PSDebug -Trace 1
Get-HyprMonitorInternal
Set-PSDebug -Trace 0
```
