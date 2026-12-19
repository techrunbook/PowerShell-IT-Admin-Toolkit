#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][object]$Server,
    [ValidateRange(0,36500)][int]$Days = 7
)

$now = [datetime]::UtcNow
$cutoff = $now.AddDays(-$Days)
VMware.VimAutomation.Core\Get-VM -Server $Server -ErrorAction Stop |
    VMware.VimAutomation.Core\Get-Snapshot -Server $Server -ErrorAction Stop |
    Where-Object { $_.Created.ToUniversalTime() -lt $cutoff } |
    ForEach-Object {
        [pscustomobject]@{
            VM = $_.VM.Name
            Snapshot = $_.Name
            SnapshotId = $_.Id
            CreatedUtc = $_.Created.ToUniversalTime().ToString('o')
            AgeDays = [math]::Floor(($now - $_.Created.ToUniversalTime()).TotalDays)
        }
    }
