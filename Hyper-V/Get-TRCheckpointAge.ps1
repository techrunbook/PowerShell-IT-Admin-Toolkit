#requires -Version 5.1
[CmdletBinding()]
param([ValidateRange(0,36500)][int]$Days = 7)

$now = [datetime]::UtcNow
$cutoff = $now.AddDays(-$Days)
Hyper-V\Get-VM -ErrorAction Stop |
    Hyper-V\Get-VMSnapshot -ErrorAction Stop |
    Where-Object { $_.CreationTime.ToUniversalTime() -lt $cutoff } |
    ForEach-Object {
        [pscustomobject]@{
            VM = $_.VMName
            Checkpoint = $_.Name
            CheckpointId = $_.Id
            CreatedUtc = $_.CreationTime.ToUniversalTime().ToString('o')
            AgeDays = [math]::Floor(($now - $_.CreationTime.ToUniversalTime()).TotalDays)
        }
    }
