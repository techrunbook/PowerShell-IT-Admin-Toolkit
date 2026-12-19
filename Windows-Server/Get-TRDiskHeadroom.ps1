#requires -Version 5.1
[CmdletBinding()]
param([ValidateRange(0,100)][int]$MinimumFreePercent = 15)

Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction Stop |
    ForEach-Object {
        $free = $null
        $state = 'Unknown'
        if ($_.Size -gt 0 -and $null -ne $_.FreeSpace) {
            $free = 100.0 * $_.FreeSpace / $_.Size
            $state = if ($free -lt $MinimumFreePercent) { 'Low' } else { 'OK' }
        }
        [pscustomobject]@{
            Drive = $_.DeviceID
            FreeGiB = if ($null -ne $free) { [math]::Round($_.FreeSpace / 1073741824.0, 2) }
            FreePercent = if ($null -ne $free) { [math]::Round($free, 2) }
            State = $state
        }
    }
