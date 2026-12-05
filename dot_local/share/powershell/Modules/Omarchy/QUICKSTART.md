# Omarchy PowerShell Module - Quick Start

## Installation

The module is already installed at `~/.local/share/powershell/Modules/Omarchy/`

Add to your PowerShell profile to auto-load:
```powershell
Import-Module Omarchy
```

## Most Common Commands

### Display Management

```powershell
# Check your displays
Get-HyprMonitorInternal    # Show laptop display name
Get-HyprMonitorExternal    # Show external monitors
Test-HyprExternalMonitorActive  # Is external monitor connected?

# Control displays
Toggle-HyprInternalMonitor  # Toggle laptop display on/off
Disable-HyprInternalMonitor # Turn off laptop when external connected
Enable-HyprInternalMonitor  # Turn on laptop display
Restart-HyprConfig         # Reload Hyprland config
```

### System Info & Updates

```powershell
Get-OmarchyVersion              # Show Omarchy version
Get-OmarchyThemeCurrent         # Show current theme
Get-PacmanPackage               # List installed packages
Invoke-OmarchyUpdate -Force     # Update everything
```

### Themes

```powershell
# Check current theme
Get-OmarchyThemeCurrent

# Change theme (examples: catppuccin, dracula, etc.)
Invoke-OmarchyThemeSet 'catppuccin'

# Reset to defaults
Invoke-OmarchyRefresh 'shell'
```

### Packages

```powershell
# Install
Install-PacmanPackage 'vim', 'git'

# Get info
Get-PacmanPackageInfo 'vim'

# Remove
Uninstall-PacmanPackage 'vim'
```

## Get Help

```powershell
# See all available commands
Get-Module Omarchy | Select-Object -ExpandProperty ExportedFunctions

# Get help for a command
Get-Help Get-HyprMonitorInternal
Get-Help Get-HyprMonitorInternal -Full
```

## Useful Scripts

### Auto-disable internal monitor when docked
```powershell
# Run this periodically in a startup script or systemd timer
Sync-HyprExternalMonitorState
```

### Check monitor status
```powershell
function Show-Monitors {
    Write-Host "Internal: $(Get-HyprMonitorInternal)"
    Write-Host "External: $(Get-HyprMonitorExternal -join ', ' )"
    Write-Host "External Active: $(Test-HyprExternalMonitorActive)"
}

Show-Monitors
```

### System health check
```powershell
function Test-OmarchyHealth {
    Write-Host "Omarchy: $(Get-OmarchyVersion)"
    Write-Host "Theme: $(Get-OmarchyThemeCurrent)"
    Write-Host "Packages: $((Get-PacmanPackage).Count)"
}

Test-OmarchyHealth
```

## Tips

- All functions support `-Verbose` for detailed output
- Functions like `Install-PacmanPackage` and `Invoke-OmarchyUpdate` support `-WhatIf` to preview changes
- Use `-Force` flag to skip confirmation prompts
- Functions return `$true`/`$false` on success/failure, so they can be used in conditions

## Troubleshooting

**Module not loading?**
```powershell
# Manual import
Import-Module ~/.local/share/powershell/Modules/Omarchy -Force

# Check if loaded
Get-Module Omarchy

# See all exported functions
Get-Module Omarchy | Select-Object -ExpandProperty ExportedFunctions
```

**Function not found?**
```powershell
# Remove and reload
Remove-Module Omarchy
Import-Module Omarchy -Force

# Verify export
Get-Module Omarchy | Select-Object -ExpandProperty ExportedFunctions | Select-Object -ExpandProperty Keys
```

**Permission issues with pacman?**
Make sure your user can run pacman/sudo without passwords:
```bash
# Check current sudoers
sudo visudo

# Example to allow pacman without password:
# %wheel ALL=(ALL) NOPASSWD: /usr/bin/pacman
```

## Next Steps

- Read the full README for complete function documentation
- Run `Get-Help <function>` for any function to see examples
- Explore function options with `-?` flag
