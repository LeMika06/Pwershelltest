<#
.SYNOPSIS
    Retourne l'uptime (durée depuis le dernier démarrage) d'un serveur Windows local ou distant.

.DESCRIPTION
    Ce script interroge Win32_OperatingSystem pour obtenir LastBootUpTime et calcule la durée écoulée.
    Supporte plusieurs machines via -ComputerName et l'utilisation de -Credential pour les connexions à distance.

.PARAMETER ComputerName
    Nom(s) d'ordinateur à interroger. Par défaut 'localhost'.

.PARAMETER Credential
    PSCredential utilisé pour les connexions à distance (optionnel).

.EXAMPLE
    .\Get-Uptime.ps1

.EXAMPLE
    .\Get-Uptime.ps1 -ComputerName Server01,Server02

.EXAMPLE
    .\Get-Uptime.ps1 -ComputerName Server01 -Credential (Get-Credential)

.NOTES
    Auteur: LeMika06
    Date: 2025-11-16
#>
[CmdletBinding(DefaultParameterSetName = 'Local')]
param(
    [Parameter(Mandatory = $false, Position = 0)]
    [string[]]$ComputerName = @('localhost'),

    [Parameter(Mandatory = $false)]
    [System.Management.Automation.PSCredential]$Credential
)

function Convert-WmiDateToDateTime {
    param(
        [Parameter(Mandatory = $true)]
        [string]$WmiDate
    )
    return [Management.ManagementDateTimeConverter]::ToDateTime($WmiDate)
}

foreach ($cn in $ComputerName) {
    try {
        if ($cn -eq 'localhost') { $target = $env:COMPUTERNAME } else { $target = $cn }

        if ($Credential) {
            $os = Get-CimInstance -ClassName Win32_OperatingSystem -ComputerName $cn -Credential $Credential -ErrorAction Stop
        }
        else {
            $os = Get-CimInstance -ClassName Win32_OperatingSystem -ComputerName $cn -ErrorAction Stop
        }

        $bootTime = Convert-WmiDateToDateTime -WmiDate $os.LastBootUpTime
        $uptime = (Get-Date) - $bootTime

        $output = [PSCustomObject]@{
            ComputerName = $target
            LastBootUp   = $bootTime
            Days         = $uptime.Days
            Hours        = $uptime.Hours
            Minutes      = $uptime.Minutes
            Seconds      = $uptime.Seconds
            TotalDays    = [math]::Round($uptime.TotalDays, 4)
            TotalHours   = [math]::Round($uptime.TotalHours, 4)
            UptimeString = "{0}j {1}h {2}m {3}s" -f $uptime.Days, $uptime.Hours, $uptime.Minutes, $uptime.Seconds
        }

        Write-Output $output
    }
    catch {
        Write-Warning "Impossible d'interroger $cn : $_"
    }
}