<#
.SYNOPSIS
  Bulk-creates the Northgate lab OU tree, security groups and users from users.csv.
.PARAMETER CsvPath
  Path to the seed CSV (default: users.csv next to this script).
.PARAMETER DefaultPassword
  Initial password for every seeded account; change at first logon is enforced.
.EXAMPLE
  .\New-LabUsers.ps1 -DefaultPassword 'Lab-Start-2026!'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$CsvPath = (Join-Path $PSScriptRoot 'users.csv'),
    [Parameter(Mandatory)][string]$DefaultPassword
)

Import-Module ActiveDirectory
$log = Join-Path $PSScriptRoot ("new-labusers-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmm'))
function Write-Log([string]$Message) {
    $line = "{0}  {1}" -f (Get-Date -Format 'u'), $Message
    $line | Tee-Object -FilePath $log -Append
}

$domainDN = (Get-ADDomain).DistinguishedName
$rootOU   = "OU=Northgate,$domainDN"
$departments = 'IT','HR','Finance','Sales','Operations'

# --- OU tree ---------------------------------------------------------------
$ous = @($rootOU, "OU=Departments,$rootOU", "OU=Workstations,$rootOU", "OU=Servers,$rootOU")
$ous += $departments | ForEach-Object { "OU=$_,OU=Departments,$rootOU" }
foreach ($ou in $ous) {
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ou'" -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name ($ou -split '[=,]')[1] -Path ($ou -split ',',2)[1] -ProtectedFromAccidentalDeletion $true
        Write-Log "Created OU $ou"
    }
}

# --- Security and distribution groups ---------------------------------------
foreach ($dept in $departments) {
    foreach ($suffix in 'Full','Read') {
        $g = "GG-$dept-$suffix"
        if (-not (Get-ADGroup -Filter "SamAccountName -eq '$g'" -ErrorAction SilentlyContinue)) {
            New-ADGroup -Name $g -SamAccountName $g -GroupScope Global -GroupCategory Security `
                -Path "OU=$dept,OU=Departments,$rootOU" -Description "Resource access: $dept ($suffix)"
            Write-Log "Created group $g"
        }
    }
    $dl = "DL-$dept"
    if (-not (Get-ADGroup -Filter "SamAccountName -eq '$dl'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $dl -SamAccountName $dl -GroupScope Global -GroupCategory Distribution `
            -Path "OU=$dept,OU=Departments,$rootOU"
        Write-Log "Created group $dl"
    }
}

# --- Users -------------------------------------------------------------------
$secure = ConvertTo-SecureString $DefaultPassword -AsPlainText -Force
$rows = Import-Csv $CsvPath
foreach ($row in $rows) {
    $sam = $row.SamAccountName.Trim()
    if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        Write-Log "SKIP $sam (exists)"; continue
    }
    $ou = if ($row.Department -match '^(IT|HR|Finance|Sales|Operations)$') {
        "OU=$($row.Department),OU=Departments,$rootOU"
    } else { "OU=Departments,$rootOU" }
    New-ADUser -Name "$($row.FirstName) $($row.LastName)" `
        -GivenName $row.FirstName -Surname $row.LastName `
        -SamAccountName $sam -UserPrincipalName "$sam@corp.lab" `
        -Title $row.Title -Department $row.Department `
        -Path $ou -AccountPassword $secure -Enabled $true `
        -ChangePasswordAtLogon $true
    Write-Log "Created user $sam in $ou"
    foreach ($g in ($row.Groups -split ';')) {
        Add-ADGroupMember -Identity $g.Trim() -Members $sam
        Write-Log "  added $sam -> $($g.Trim())"
    }
}
Write-Log ("Done. {0} rows processed." -f $rows.Count)
