#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path $PSScriptRoot 'Get-TRRecoveryPointAge.ps1'
$common = @{ Workload='VM01'; Copy='Local'; RpoMinutes=240; AsOf='2026-12-23T14:00:00Z' }
foreach ($row in @(
    @{Point='2026-12-23T08:00:00Z';Status='OverRPO';Extra=7200},
    @{Point='2026-12-23T10:00:00Z';Status='WithinRPO';Extra=0},
    @{Point='2026-12-23T15:30:00+05:30';Status='WithinRPO';Extra=0},
    @{Point='2026-12-23T09:59:59Z';Status='OverRPO';Extra=1},
    @{Point='2026-12-23T14:00:00Z';Status='WithinRPO';Extra=0}
)) {
    $r = & $scriptPath @common -Point $row.Point
    if ($r.Status -ne $row.Status -or $r.OverBySeconds -ne $row.Extra) { throw $row.Point }
}
$r = & $scriptPath @common -Missing
if ($r.Status -ne 'Missing' -or $null -ne $r.AgeSeconds) { throw 'Missing point test failed' }
foreach ($value in @('2026-12-23T15:00:00Z','2026-12-23T10:00:00','2026-02-30T10:00:00Z')) {
    $rejected = $false
    try { $null = & $scriptPath @common -Point $value } catch { $rejected = $true }
    if (-not $rejected) { throw "Unexpected acceptance of $value" }
}
'PASS 9 recovery point checks'
