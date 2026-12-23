$ErrorActionPreference = 'Stop'
$copy = Join-Path $PSScriptRoot 'Measure-TRCopySample.ps1'
$dns = Join-Path $PSScriptRoot 'Compare-TRPrivateEndpointDns.ps1'
$sample = & $copy 1GB 16384 128
if ($sample.MiBPerSecond -ne 8 -or $sample.FilesPerSecond -ne 128 -or $sample.MeanKiBPerFile -ne 64) { throw 'Small files' }
if ((& $copy 1GB 1 16).MiBPerSecond -ne 64) { throw 'Large file' }
if ((& $copy 0 1 0.5).FilesPerSecond -ne 2) { throw 'Empty file' }
$rejected = $false
try { & $copy 1 1 0 } catch { $rejected = $true }
if (!$rejected) { throw 'Zero duration accepted' }
$params = @{Name='example.blob.core.windows.net';ExpectedIP='10.20.1.4'}
$cases = @{
    Match = @('10.20.1.4','10.20.1.4')
    Mixed = @('10.20.1.5','10.20.1.4')
    Unexpected = @('192.0.2.1')
    NoARecord = @()
}
foreach ($state in $cases.Keys) {
    $result = & $dns @params -Answers $cases[$state]
    if ($result.State -ne $state) { throw "Expected $state" }
}
& {
    function Resolve-DnsName { throw 'Simulated resolver timeout' }
    if ((& $dns @params).State -ne 'LookupError') { throw 'Timeout' }
}
& {
    function Resolve-DnsName {
        [pscustomobject]@{Type='A'; Section='Additional'; IPAddress='192.0.2.1'}
        [pscustomobject]@{Type='CNAME'; Section='Answer'}
        [pscustomobject]@{Type='A'; Section='Answer'; IPAddress='10.20.1.4'}
    }
    if ((& $dns @params).State -ne 'Match') { throw 'Answer selection' }
}
'PASS 10 offline checks'
