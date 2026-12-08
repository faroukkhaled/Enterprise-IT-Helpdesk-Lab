<#
.SYNOPSIS
  Grants or revokes access by group membership and logs a ticket.
  Access changes need a manager approval reference (ticket or email).
.EXAMPLE
  .\Set-UserPermissions.ps1 -SamAccountName sfarouk -Group 'GG-Finance-Full' -Action Add -ApprovalRef 'NG-1022'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$SamAccountName,
    [Parameter(Mandatory)][string]$Group,
    [Parameter(Mandatory)][ValidateSet('Add','Remove')][string]$Action,
    [Parameter(Mandatory)][string]$ApprovalRef
)
Import-Module ActiveDirectory

if ($Action -eq 'Add') {
    Add-ADGroupMember -Identity $Group -Members $SamAccountName
} else {
    Remove-ADGroupMember -Identity $Group -Members $SamAccountName -Confirm:$false
}
$now = (Get-ADUser $SamAccountName -Properties MemberOf).MemberOf |
    ForEach-Object { (Get-ADGroup $_).SamAccountName }
Write-Host "$SamAccountName is now member of: $($now -join ', ')"

& (Join-Path $PSScriptRoot 'New-HelpdeskTicket.ps1') -Requester $SamAccountName `
    -Category 'Access request' -Priority 'P3' `
    -Summary "$Action $SamAccountName $($Action -eq 'Add' ? 'to' : 'from') $Group (approval $ApprovalRef)" `
    -Resolution "Membership $($Action.ToLower())ed per approval $ApprovalRef; effective after next logon." `
    -Status 'Resolved' | Format-Table
