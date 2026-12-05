#Requires -Version 7.0

# Root module for Omarchy PowerShell Module
# Dot-source individual function files

$FunctionPath = Join-Path $PSScriptRoot 'public'

# Load all function files from the public directory
Get-ChildItem -Path $FunctionPath -Filter '*.ps1' -ErrorAction SilentlyContinue |
    ForEach-Object {
        . $_.FullName
    }

# Export all functions
Export-ModuleMember -Function @(
    # Hyprland Monitor Management
    'Get-HyprMonitorInternal'
    'Get-HyprMonitorExternal'
    'Test-HyprExternalMonitorActive'
    'Enable-HyprInternalMonitor'
    'Disable-HyprInternalMonitor'
    'Toggle-HyprInternalMonitor'
    'Sync-HyprExternalMonitorState'
    'Restart-HyprConfig'
    
    # Hyprland Toggle Management
    'Get-HyprToggleStatus'
    'Enable-HyprToggle'
    'Disable-HyprToggle'
    'Toggle-HyprToggle'
    
    # Pacman Package Management
    'Get-PacmanPackage'
    'Install-PacmanPackage'
    'Get-PacmanPackageInfo'
    'Uninstall-PacmanPackage'
    
    # Omarchy System Commands
    'Invoke-OmarchyCommand'
    'Get-OmarchyVersion'
    'Invoke-OmarchyThemeSet'
    'Get-OmarchyThemeCurrent'
    'Invoke-OmarchyRefresh'
    'Invoke-OmarchyRestart'
    'Invoke-OmarchyUpdate'
)
