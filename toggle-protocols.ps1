<#
.SYNOPSIS
    Toggles cryptographic protocols (secure vs insecure) on the system.
    Please test thoroughly in a non-production environment before deploying widely.
    Make sure to run as Administrator or with appropriate privileges.

.NOTES
    Author        : Joseph Compton
    GitHub        : https://github.com/josephbcompton08
    Date Created  : 2024-09-27
    Last Modified : 2024-09-27
    Version       : 1.0

.TESTED ON
    Date(s) Tested  : 2024-09-27
    Tested By       : Joseph Compton
    Systems Tested  : Windows Server 2019 Datacenter, Build 1809
    PowerShell Ver. : 5.1.17763.6189
#>

# Variable to determine if we want to make the computer secure or insecure
$makeSecure = $true

# Check if the script is run as Administrator
function Check-Admin {
    $identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object System.Security.Principal.WindowsPrincipal($identity)
    $principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Main script
if (-not (Check-Admin)) {
    Write-Error "Access Denied. Please run with Administrator privileges."
    exit 1
}

# Define protocol registry paths and toggle logic
$protocols = @(
    "SSL 2.0",
    "SSL 3.0",
    "TLS 1.0",
    "TLS 1.1",
    "TLS 1.2"
)

foreach ($protocol in $protocols) {
    $serverPath = "HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\$protocol\Server"
    $clientPath = "HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\$protocol\Client"

    if ($makeSecure) {
        if ($protocol -in @("TLS 1.2")) {
            $enabled = 1; $disabledByDefault = 0
            $action = "enabled"
        } else {
            $enabled = 0; $disabledByDefault = 1
            $action = "disabled"
        }
    } else {
        if ($protocol -in @("TLS 1.2")) {
            $enabled = 0; $disabledByDefault = 1
            $action = "disabled"
        } else {
            $enabled = 1; $disabledByDefault = 0
            $action = "enabled"
        }
    }

    New-Item -Path $serverPath -Force | Out-Null
    New-ItemProperty -Path $serverPath -Name 'Enabled' -Value $enabled -PropertyType 'DWord' -Force | Out-Null
    New-ItemProperty -Path $serverPath -Name 'DisabledByDefault' -Value $disabledByDefault -PropertyType 'DWord' -Force | Out-Null

    New-Item -Path $clientPath -Force | Out-Null
    New-ItemProperty -Path $clientPath -Name 'Enabled' -Value $enabled -PropertyType 'DWord' -Force | Out-Null
    New-ItemProperty -Path $clientPath -Name 'DisabledByDefault' -Value $disabledByDefault -PropertyType 'DWord' -Force | Out-Null

    Write-Host "$protocol has been $action."
}

Write-Host "Please reboot for settings to take effect."
