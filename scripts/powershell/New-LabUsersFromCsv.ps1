<#
.SYNOPSIS
    Creates Active Directory users in bulk from a CSV file (lab use).

.DESCRIPTION
    Reads a CSV with the columns FirstName, LastName, Department and Title,
    builds the logon name as firstname.lastname, creates the department OU
    under the base OU when it does not exist, and creates each account with a
    temporary password that must be changed at first logon.

    Supports -WhatIf, so the whole run can be previewed before any change.

.PARAMETER CsvPath
    Path to the CSV file. See lab-users.sample.csv in this folder.

.PARAMETER BaseOU
    Distinguished name of the OU that holds the department OUs,
    for example "OU=Company,DC=lab,DC=local".

.PARAMETER TemporaryPassword
    Initial password as a SecureString. If omitted, you are prompted for it.

.EXAMPLE
    .\New-LabUsersFromCsv.ps1 -CsvPath .\lab-users.sample.csv -BaseOU "OU=Company,DC=lab,DC=local" -WhatIf

.EXAMPLE
    .\New-LabUsersFromCsv.ps1 -CsvPath .\lab-users.sample.csv -BaseOU "OU=Company,DC=lab,DC=local"

.NOTES
    Author : Leonardo Picanço Queiroz Fontinele
    Version: 1.0
    Run on a domain controller or a machine with RSAT (ActiveDirectory module).
    Built for the lab described in labs/active-directory-helpdesk. Do not use real people's data.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateScript({ Test-Path -Path $_ -PathType Leaf })]
    [string]$CsvPath,

    [Parameter(Mandatory)]
    [string]$BaseOU,

    [securestring]$TemporaryPassword
)

Import-Module ActiveDirectory -ErrorAction Stop

if (-not $TemporaryPassword) {
    $TemporaryPassword = Read-Host -Prompt 'Temporary password for the new accounts' -AsSecureString
}

$domain = (Get-ADDomain).DNSRoot
$users  = Import-Csv -Path $CsvPath

function Get-PlainName {
    param([string]$Text)
    # Removes accents and spaces so the logon name is ASCII only: "Joao.Conceicao"
    $normalized = $Text.Normalize([Text.NormalizationForm]::FormD)
    $chars = $normalized.ToCharArray() | Where-Object {
        [Globalization.CharUnicodeInfo]::GetUnicodeCategory($_) -ne [Globalization.UnicodeCategory]::NonSpacingMark
    }
    (-join $chars) -replace '[^a-zA-Z0-9]', ''
}

$created = 0
$skipped = 0

foreach ($user in $users) {
    $sam = ('{0}.{1}' -f (Get-PlainName $user.FirstName), (Get-PlainName $user.LastName)).ToLower()
    if ($sam.Length -gt 20) { $sam = $sam.Substring(0, 20) }

    $ouPath = "OU=$($user.Department),$BaseOU"
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ouPath'" -ErrorAction SilentlyContinue)) {
        if ($PSCmdlet.ShouldProcess($ouPath, 'Create OU')) {
            New-ADOrganizationalUnit -Name $user.Department -Path $BaseOU -ProtectedFromAccidentalDeletion $true
        }
    }

    if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        Write-Warning "User $sam already exists - skipped."
        $skipped++
        continue
    }

    $params = @{
        Name                  = "$($user.FirstName) $($user.LastName)"
        GivenName             = $user.FirstName
        Surname               = $user.LastName
        DisplayName           = "$($user.FirstName) $($user.LastName)"
        SamAccountName        = $sam
        UserPrincipalName     = "$sam@$domain"
        Department            = $user.Department
        Title                 = $user.Title
        Path                  = $ouPath
        AccountPassword       = $TemporaryPassword
        ChangePasswordAtLogon = $true
        Enabled               = $true
    }

    if ($PSCmdlet.ShouldProcess($sam, "Create user in $ouPath")) {
        New-ADUser @params
        Write-Host "Created $sam in $ouPath" -ForegroundColor Green
        $created++
    }
}

Write-Host "`nDone. Created: $created  Skipped: $skipped" -ForegroundColor Cyan
