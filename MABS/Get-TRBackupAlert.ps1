#requires -Version 5.1
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Server)

# Preserve native alert objects for inspection in the backup management shell.
$alerts = @(Get-DPMAlert -DPMServerName $Server -ErrorAction Stop)
Write-Verbose ("Active alerts returned for {0} = {1}" -f $Server, $alerts.Count)
$alerts
