# Omarchy PowerShell Module

A comprehensive PowerShell module for managing Omarchy Linux tooling, including Hyprland window manager configuration, pacman package management, and Omarchy system commands.

## Installation

The module is located at:
```
~/.local/share/powershell/Modules/Omarchy/
```

It will be automatically discovered by PowerShell if this directory is in your `$PROFILE` module path.

### Quick Setup

Add to your PowerShell profile (`$PROFILE`):
```powershell
Import-Module Omarchy
```

## Features

### Hyprland Monitor Management
Automatically manage laptop and external displays with Hyprland.

- **`Get-HyprMonitorInternal`** - Get the internal (laptop) display name
- **`Get-HyprMonitorExternal`** - Get list of active external monitors
- **`Test-HyprExternalMonitorActive`** - Check if external monitor is connected
- **`Enable-HyprInternalMonitor`** - Enable the internal display
- **`Disable-HyprInternalMonitor`** - Disable internal display (when external monitor active)
- **`Toggle-HyprInternalMonitor`** - Toggle internal display state
- **`Sync-HyprExternalMonitorState`** - Auto-sync display state based on external monitor
- **`Restart-HyprConfig`** - Reload Hyprland configuration

### Hyprland Toggle Management
Manage Hyprland persistent toggle flags.

- **`Get-HyprToggleStatus`** - Check if a toggle is enabled
- **`Enable-HyprToggle`** - Enable a toggle flag
- **`Disable-HyprToggle`** - Disable a toggle flag
- **`Toggle-HyprToggle`** - Toggle a flag on/off

### Pacman Package Management
Manage Arch Linux packages.

- **`Get-PacmanPackage`** - List installed packages (as hashtable or JSON)
- **`Install-PacmanPackage`** - Install one or more packages
- **`Get-PacmanPackageInfo`** - Get detailed package information
- **`Uninstall-PacmanPackage`** - Remove packages

### Omarchy System Commands
Wrapper functions for Omarchy CLI commands.

- **`Invoke-OmarchyCommand`** - Run any Omarchy command
- **`Get-OmarchyVersion`** - Get Omarchy version
- **`Invoke-OmarchyThemeSet`** - Apply a theme
- **`Get-OmarchyThemeCurrent`** - Get active theme
- **`Invoke-OmarchyRefresh`** - Reset component to defaults
- **`Invoke-OmarchyRestart`** - Restart a service
- **`Invoke-OmarchyUpdate`** - Update the system

## Usage Examples

### Monitor Management

```powershell
# Check laptop display name
$internal = Get-HyprMonitorInternal
Write-Host "Laptop: $internal"

# Check external monitors
$external = Get-HyprMonitorExternal
foreach ($monitor in $external) {
    Write-Host "External: $monitor"
}

# Disable internal display when external monitor connected
if (Test-HyprExternalMonitorActive) {
    Disable-HyprInternalMonitor
    Write-Host "Internal monitor disabled"
}

# Toggle internal display
Toggle-HyprInternalMonitor

# Auto-sync based on external monitor presence
Sync-HyprExternalMonitorState
```

### Toggle Management

```powershell
# Check if a toggle is enabled
if (Get-HyprToggleStatus 'internal-monitor-disable') {
    Write-Host "Internal monitor is disabled"
}

# Enable a specific toggle
Enable-HyprToggle 'my-custom-toggle'

# Toggle on/off
Toggle-HyprToggle 'feature-flag'
```

### Package Management

```powershell
# Get all installed packages
$packages = Get-PacmanPackage
Write-Host "Total packages: $($packages.Count)"

# Get as JSON
$json = Get-PacmanPackage -AsJson

# Install packages
Install-PacmanPackage 'vim', 'git', 'htop'

# Get package info
Get-PacmanPackageInfo 'vim' | Format-Table

# Uninstall with dependencies
Uninstall-PacmanPackage 'vim' -RemoveDependencies
```

### Omarchy System

```powershell
# Check version
$version = Get-OmarchyVersion
Write-Host "Omarchy: $version"

# Get current theme
$theme = Get-OmarchyThemeCurrent
Write-Host "Theme: $theme"

# Change theme
Invoke-OmarchyThemeSet 'catppuccin'

# Refresh shell config
Invoke-OmarchyRefresh 'shell'

# Restart shell service
Invoke-OmarchyRestart 'shell'

# System update
Invoke-OmarchyUpdate -Force
```

## Function Reference

Each function includes full PowerShell help documentation. Access it with:

```powershell
Get-Help <function-name>
Get-Help <function-name> -Full
Get-Help <function-name> -Online
```

Example:
```powershell
Get-Help Enable-HyprInternalMonitor -Full
```

## Requirements

- PowerShell 7.0 or later
- Omarchy Linux system
- Hyprland window manager (for monitor functions)
- pacman package manager (for package functions)

## Troubleshooting

### Module not found
Ensure the module directory is in your PowerShell module path:
```powershell
$env:PSModulePath -split ';'
```

If `~/.local/share/powershell/Modules/` is not listed, add it to your `$PROFILE`:
```powershell
$PSModulePath = $env:PSModulePath + ":" + "$HOME/.local/share/powershell/Modules"
$env:PSModulePath = $PSModulePath
```

### Commands not found after import
Reload the module:
```powershell
Remove-Module Omarchy -ErrorAction SilentlyContinue
Import-Module Omarchy -Force
```

### Permission issues
Package installation functions use `sudo` for non-root users. Ensure your user can execute pacman without password prompts (configure sudoers if needed).

## Development

The module structure:
```
Omarchy/
├── Omarchy.psd1              # Module manifest
├── Omarchy.psm1              # Root module (loader)
└── public/                   # Function implementations
    ├── Get-HyprMonitor*.ps1
    ├── Enable-Hypr*.ps1
    ├── Disable-Hypr*.ps1
    ├── Toggle-Hypr*.ps1
    ├── Get-Pacman*.ps1
    ├── Install-Pacman*.ps1
    ├── Uninstall-Pacman*.ps1
    ├── Invoke-Omarchy*.ps1
    └── Get-Omarchy*.ps1
```

Each function is in its own file and dot-sourced by the root module.

## License

Part of the Omarchy project. See https://omarchy.org for details.
