# Omarchy PowerShell Module - Function Index

## Module Overview
- **Module Name:** Omarchy
- **Version:** 1.0.0
- **Path:** `~/.local/share/powershell/Modules/Omarchy/`
- **Functions Exported:** 23
- **Requirements:** PowerShell 7.0+, Arch Linux with Omarchy

## Hyprland Monitor Management (8 functions)

| Function | Description |
|----------|-------------|
| `Get-HyprMonitorInternal` | Get the internal (laptop) display name |
| `Get-HyprMonitorExternal` | Get list of active external monitors |
| `Test-HyprExternalMonitorActive` | Check if external monitor is currently connected |
| `Enable-HyprInternalMonitor` | Enable the internal/laptop display |
| `Disable-HyprInternalMonitor` | Disable internal display (if external monitor active) |
| `Toggle-HyprInternalMonitor` | Toggle internal display on/off |
| `Sync-HyprExternalMonitorState` | Auto-sync display state based on external monitor presence |
| `Restart-HyprConfig` | Reload Hyprland configuration |

**Common Workflow:**
```powershell
# Check display status
Get-HyprMonitorInternal
Get-HyprMonitorExternal
Test-HyprExternalMonitorActive

# Control displays
Toggle-HyprInternalMonitor
Sync-HyprExternalMonitorState
Restart-HyprConfig
```

## Hyprland Toggle Management (4 functions)

| Function | Description |
|----------|-------------|
| `Get-HyprToggleStatus -Name <string>` | Check if toggle flag is enabled |
| `Enable-HyprToggle -Name <string>` | Enable a toggle flag |
| `Disable-HyprToggle -Name <string>` | Disable a toggle flag |
| `Toggle-HyprToggle -Name <string>` | Toggle flag on/off |

**Example:**
```powershell
Toggle-HyprToggle 'internal-monitor-disable'
Get-HyprToggleStatus 'internal-monitor-disable'
```

## Pacman Package Management (4 functions)

| Function | Description |
|----------|-------------|
| `Get-PacmanPackage [-AsJson]` | List all installed packages |
| `Install-PacmanPackage <name> [...]` | Install packages (with sudo) |
| `Get-PacmanPackageInfo <name> [...]` | Get package metadata |
| `Uninstall-PacmanPackage <name> [...] [-RemoveDependencies]` | Remove packages |

**Examples:**
```powershell
# List packages
Get-PacmanPackage
(Get-PacmanPackage).Count  # Total count

# Install
Install-PacmanPackage 'vim', 'git'

# Get info
Get-PacmanPackageInfo 'vim' | Format-Table

# Remove
Uninstall-PacmanPackage 'vim' -RemoveDependencies -Confirm
```

## Omarchy System Commands (7 functions)

| Function | Description |
|----------|-------------|
| `Invoke-OmarchyCommand <command> [args...]` | Run any omarchy CLI command |
| `Get-OmarchyVersion` | Get installed Omarchy version |
| `Get-OmarchyThemeCurrent` | Get currently active theme |
| `Invoke-OmarchyThemeSet <theme>` | Apply a theme |
| `Invoke-OmarchyRefresh <component> [-ConfigFile <path>]` | Reset component to defaults |
| `Invoke-OmarchyRestart <component>` | Restart a service/component |
| `Invoke-OmarchyUpdate [-Force]` | Update the entire Omarchy system |

**Examples:**
```powershell
# System info
Get-OmarchyVersion
Get-OmarchyThemeCurrent

# Theme management
Invoke-OmarchyThemeSet 'catppuccin'

# Services
Invoke-OmarchyRestart 'shell'
Invoke-OmarchyRefresh 'shell'

# Updates
Invoke-OmarchyUpdate -Force
```

## Function Argument Patterns

### Common Parameters (All functions)
- `-Verbose` - Show detailed output
- `-Debug` - Debug information
- `-ErrorAction` - Control error handling
- `-ErrorVariable` - Capture errors

### WhatIf/Confirm Functions
These support `-WhatIf` and `-Confirm`:
- `Install-PacmanPackage`
- `Uninstall-PacmanPackage`
- `Invoke-OmarchyThemeSet`
- `Invoke-OmarchyRefresh`
- `Invoke-OmarchyUpdate`

### Force Parameter
Skip confirmation prompts:
- `Invoke-OmarchyRefresh -Force`
- `Invoke-OmarchyUpdate -Force`
- `Invoke-OmarchyThemeSet <theme>`

## Module File Structure

```
~/.local/share/powershell/Modules/Omarchy/
├── Omarchy.psd1                    # Module manifest
├── Omarchy.psm1                    # Root module loader
├── README.md                       # Full documentation
├── QUICKSTART.md                   # Quick reference guide
├── FUNCTIONS.md                    # This file
└── public/
    ├── Get-HyprMonitor*.ps1       # Monitor query functions
    ├── Enable-Hypr*.ps1           # Enable/enable functions
    ├── Disable-Hypr*.ps1          # Disable functions
    ├── Toggle-Hypr*.ps1           # Toggle functions
    ├── Restart-HyprConfig.ps1
    ├── Sync-HyprExternalMonitorState.ps1
    ├── Test-HyprExternalMonitorActive.ps1
    ├── Get-Pacman*.ps1            # Package query functions
    ├── Install-PacmanPackage.ps1  # Package install
    ├── Uninstall-PacmanPackage.ps1 # Package removal
    ├── Invoke-Omarchy*.ps1        # Omarchy system commands
    ├── Get-Omarchy*.ps1           # Omarchy info commands
    └── Monitor-AutoDisableInternal.ps1 # Reference script
```

## Quick Help

### Get help for a function
```powershell
Get-Help Get-HyprMonitorInternal
Get-Help Get-HyprMonitorInternal -Full
Get-Help Get-HyprMonitorInternal -Examples
```

### List all functions
```powershell
Get-Module Omarchy | Select-Object -ExpandProperty ExportedFunctions
```

### Find functions by pattern
```powershell
Get-Command -Module Omarchy -Name "*Hypr*"
Get-Command -Module Omarchy -Name "*Pacman*"
Get-Command -Module Omarchy -Name "*Omarchy*"
```

## Return Values

### Boolean Functions
Return `$true` on success, `$false` on failure:
- `Test-HyprExternalMonitorActive`
- `Enable-HyprToggle`
- `Disable-HyprToggle`
- `Disable-HyprInternalMonitor`
- `Install-PacmanPackage`
- `Uninstall-PacmanPackage`
- `Invoke-OmarchyThemeSet`
- `Invoke-OmarchyRefresh`
- `Invoke-OmarchyRestart`
- `Invoke-OmarchyUpdate`

### String Functions
Return text output:
- `Get-HyprMonitorInternal` - Monitor name
- `Get-HyprMonitorExternal` - Array of monitor names
- `Get-OmarchyVersion` - Version string
- `Get-OmarchyThemeCurrent` - Theme name
- `Get-PacmanPackage` - Hashtable or JSON
- `Get-PacmanPackageInfo` - PSCustomObject[]
- `Invoke-OmarchyCommand` - Command output

### Void Functions
No return value:
- `Restart-HyprConfig`
- `Toggle-HyprInternalMonitor`
- `Toggle-HyprToggle`
- `Enable-HyprInternalMonitor`
- `Sync-HyprExternalMonitorState`
- `Invoke-OmarchyRestart`

## Common Errors & Solutions

### "Command not found"
```powershell
# Reload the module
Import-Module Omarchy -Force
```

### hyprctl errors
Ensure Hyprland is running:
```powershell
$HYPRLAND_INSTANCE_SIGNATURE  # Should show instance name
```

### sudo password prompts
Configure passwordless sudo for pacman if needed.

### Package already installed
`Install-PacmanPackage` skips already-installed packages automatically.

## Tips & Tricks

### Chain multiple operations
```powershell
Test-HyprExternalMonitorActive -and (Disable-HyprInternalMonitor)
```

### Script examples
```powershell
# Auto-disable internal monitor on external detection
while ($true) {
    Sync-HyprExternalMonitorState
    Start-Sleep -Seconds 5
}

# Install development tools
'vim', 'git', 'docker', 'code' | ForEach-Object {
    Install-PacmanPackage $_
}
```

## See Also

- [README.md](README.md) - Full module documentation
- [QUICKSTART.md](QUICKSTART.md) - Quick reference guide
- Omarchy: https://omarchy.org
- Hyprland: https://hyprland.org
