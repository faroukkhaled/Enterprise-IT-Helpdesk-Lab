<#
.SYNOPSIS
  Help desk password reset: verifies the account, resets the password, unlocks,
  forces change at next logon, and logs a ticket. Lab password is read from the
  console, never hard-coded.
.EXAMPLE
  .\Reset-UserPassword.ps1 -SamAccountName lmustafa
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$SamAccountName,
    [switch]$UnlockOnly
)
Import-Module ActiveDirectory

$user = Get-ADUser -Identity $SamAccountName -Properties LockedOut, Department, Title
if (-not $user) { throw "User $SamAccountName not found." }

Write-Host "Reset for: $($user.Name) - $($user.Department) / $($user.Title)"
Write-Host "Verify the caller against HR records before proceeding (name, department, manager)."
$confirm = Read-Host "Caller verified? (yes/no)"
if ($confirm -ne 'yes') { Write-Warning "Aborted: caller not verified."; return }

if ($user.LockedOut) {
    Unlock-ADAccount -Identity $SamAccountName
    Write-Host "Account unlocked."
}

if (-not $UnlockOnly) {
    $new = Read-Host "Temporary password" -AsSecureString
    Set-ADAccountPassword -Identity $SamAccountName -Reset -NewPassword $new
    Set-ADUser -Identity $SamAccountName -ChangePasswordAtLogon $true
    Write-Host "Password reset; change enforced at next logon. Deliver it by phone, never email/chat."
}

& (Join-Path $PSScriptRoot 'New-HelpdeskTicket.ps1') -Requester $SamAccountName `
    -Category 'Password reset' -Priority 'P2' `
    -Summary "Password reset$(if($user.LockedOut){' + lockout'}) for $($user.Name)" `
    -Resolution 'Caller verified, account unlocked, temporary password set, change at logon enforced.' `
    -Status 'Resolved' | Format-Table
