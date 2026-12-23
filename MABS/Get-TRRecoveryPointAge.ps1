#Requires -Version 5.1
<#
.SYNOPSIS
Compare the latest usable recovery point of one workload and copy with its RPO.
.DESCRIPTION
Use timestamps with Z or an explicit UTC offset. Pass -Missing only for a
confirmed absence of usable points. A failed inventory is not an absence.
Returns a single object. No network, MABS, or filesystem operations.
#>
[CmdletBinding(DefaultParameterSetName='Known')]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Workload,
    [Parameter(Mandatory)][ValidateSet('Local','Online')][string]$Copy,
    [Parameter(Mandatory)][ValidateRange(1,5256000)][int]$RpoMinutes,
    [Parameter(Mandatory,ParameterSetName='Known')][string]$Point,
    [Parameter(Mandatory,ParameterSetName='Missing')][switch]$Missing,
    [string]$AsOf = [DateTimeOffset]::UtcNow.ToString('o')
)
function ConvertTo-TRInstant {
    param([string]$Value)
    if ($Value -cnotmatch '^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d{1,7})?(Z|[+-]\d\d:\d\d)$') {
        throw 'Use ISO 8601 with seconds and a timezone, such as 2026-12-23T08:00:00Z.'
    }
    return [DateTimeOffset]::Parse($Value, [Globalization.CultureInfo]::InvariantCulture).ToUniversalTime()
}
if ([string]::IsNullOrWhiteSpace($Workload)) { throw 'Workload is required.' }
$now = ConvertTo-TRInstant $AsOf
$stamp = $null
$ageSeconds = $null
$overSeconds = $null
if ($PSCmdlet.ParameterSetName -eq 'Missing') {
    if (-not $Missing) { throw 'Supply a point or explicitly confirm -Missing.' }
    $state = 'Missing'
} else {
    $instant = ConvertTo-TRInstant $Point
    $elapsed = $now - $instant
    if ($elapsed.Ticks -lt 0) { throw 'Recovery point is later than the assessment time.' }
    $limit = [TimeSpan]::FromMinutes($RpoMinutes)
    $state = if ($elapsed -gt $limit) { 'OverRPO' } else { 'WithinRPO' }
    $stamp = $instant.ToString('o')
    $ageSeconds = $elapsed.TotalSeconds
    $overSeconds = [Math]::Max(0.0, ($elapsed - $limit).TotalSeconds)
}
[PSCustomObject]@{
    Workload = $Workload
    Copy = $Copy
    AsOfUtc = $now.ToString('o')
    PointUtc = $stamp
    RpoMinutes = $RpoMinutes
    AgeSeconds = $ageSeconds
    OverBySeconds = $overSeconds
    Status = $state
}
