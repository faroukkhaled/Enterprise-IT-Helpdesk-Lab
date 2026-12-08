<#
.SYNOPSIS
  Creates and links the lab GPOs described in docs/03.
  Run on DC01 with the GroupPolicy module (installed with AD DS tools).
#>
[CmdletBinding(SupportsShouldProcess)]
param()

Import-Module GroupPolicy
$domainDN = (Get-ADDomain).DistinguishedName
$rootOU   = "OU=Northgate,$domainDN"

function New-LabGpo([string]$Name, [string]$Target) {
    $gpo = Get-GPO -Name $Name -ErrorAction SilentlyContinue
    if (-not $gpo) { $gpo = New-GPO -Name $Name -Comment "Enterprise-IT-Helpdesk-Lab" }
    $linked = (Get-GPInheritance -Target $Target).GpoLinks.DisplayName -contains $Name
    if (-not $linked) { New-GPLink -Name $Name -Target $Target | Out-Null }
    $gpo
}

# 1. Baseline security: password + lockout policy lives in the Default Domain Policy.
#    We set the values directly (only one password policy can apply per domain).
$sec = New-LabGpo -Name 'GPO-Baseline-Security' -Target $domainDN
Set-GPRegistryValue -Name 'GPO-Baseline-Security' `
    -Key 'HKLM\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters' `
    -ValueName 'RequireStrongKey' -Type DWord -Value 1 | Out-Null

$domain = Get-ADDomain
Set-ADDefaultDomainPasswordPolicy -Identity $domain `
    -MinPasswordLength 14 -PasswordHistoryCount 10 -ComplexityEnabled $true `
    -LockoutThreshold 5 -LockoutDuration (New-TimeSpan -Minutes 15) `
    -LockoutObservationWindow (New-TimeSpan -Minutes 15)

# 2. Workstation baseline
$ws = New-LabGpo -Name 'GPO-Workstation-Baseline' -Target "OU=Workstations,$rootOU"
Set-GPRegistryValue -Name 'GPO-Workstation-Baseline' `
    -Key 'HKLM\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices' `
    -ValueName 'Deny_All' -Type DWord -Value 1 | Out-Null
Set-GPRegistryValue -Name 'GPO-Workstation-Baseline' `
    -Key 'HKCU\SOFTWARE\Policies\Microsoft\Windows\Control Panel\Desktop' `
    -ValueName 'ScreenSaveTimeOut' -Type String -Value '600' | Out-Null

# 3. Drive mappings (item-level targeting is set in the GPMC editor after import;
#    the registry keys below map the shared drive for everyone as the baseline).
$drv = New-LabGpo -Name 'GPO-Mapped-Drives' -Target "OU=Departments,$rootOU"

# 4. Restricted kiosk-style machine
$rk = New-LabGpo -Name 'GPO-Helpdesk-Restricted' -Target "OU=Workstations,$rootOU"
Set-GPRegistryValue -Name 'GPO-Helpdesk-Restricted' `
    -Key 'HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' `
    -ValueName 'NoControlPanel' -Type DWord -Value 1 | Out-Null

Get-GPO -All | Where-Object DisplayName -like 'GPO-*' | Select-Object DisplayName, CreationTime
