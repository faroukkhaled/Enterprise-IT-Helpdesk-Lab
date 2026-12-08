<#
.SYNOPSIS
  Appends a ticket to the lab ticket log (CSV). Used standalone and by the
  Reset-UserPassword / Set-UserPermissions scripts.
.PARAMETER LogPath
  Defaults to ..\scenarios\tickets\tickets-log.csv relative to this script.
.EXAMPLE
  .\New-HelpdeskTicket.ps1 -Requester 'lmustafa' -Category 'Password reset' `
      -Priority P2 -Summary 'User locked out after phone change' -Status Open
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Requester,
    [Parameter(Mandatory)][ValidateSet('Password reset','Access request','Network','Account lockout','Hardware','Software','Onboarding','Printing')][string]$Category,
    [Parameter(Mandatory)][ValidateSet('P1','P2','P3','P4')][string]$Priority,
    [Parameter(Mandatory)][string]$Summary,
    [string]$Resolution = '',
    [ValidateSet('Open','In progress','Resolved','Closed')][string]$Status = 'Open',
    [string]$LogPath = (Join-Path $PSScriptRoot '..\scenarios\tickets\tickets-log.csv')
)
$row = [pscustomobject]@{
    TicketId   = 'NG-{0:d4}' -f (([int]((Import-Csv $LogPath -ErrorAction SilentlyContinue | Measure-Object).Count)) + 1001)
    Opened     = Get-Date -Format 'yyyy-MM-dd HH:mm'
    Requester  = $Requester
    Category   = $Category
    Priority   = $Priority
    Summary    = $Summary
    Status     = $Status
    Resolution = $Resolution
}
$row | Export-Csv -Path $LogPath -Append -NoTypeInformation
$row
