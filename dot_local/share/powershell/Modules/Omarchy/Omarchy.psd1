@{
    RootModule        = 'Omarchy.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = '12345678-1234-1234-1234-123456789012'
    Author            = 'Gaspaq'
    CompanyName       = 'Omarchy'
    Description       = 'PowerShell module for managing Omarchy Linux tooling'
    PowerShellVersion = '7.0'

    FunctionsToExport = @(
        # Hyprland Monitor Management
        'Get-HyprMonitorInternal'
        'Get-HyprMonitorExternal'
        'Test-HyprExternalMonitorActive'
        'Enable-HyprInternalMonitor'
        'Disable-HyprInternalMonitor'
        'Toggle-HyprInternalMonitor'
        'Sync-HyprExternalMonitorState'
        'Restart-HyprConfig'
        'Get-HyprMonitorExternal'
        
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

    NestedModules     = @()
    PrivateData       = @{
        PSData = @{
            Tags       = @('Omarchy', 'Hyprland', 'Linux', 'Package-Management')
            LicenseUri = ''
            ProjectUri = 'https://omarchy.org'
            ReleaseNotes = 'Initial release of Omarchy PowerShell module'
        }
    }
}
