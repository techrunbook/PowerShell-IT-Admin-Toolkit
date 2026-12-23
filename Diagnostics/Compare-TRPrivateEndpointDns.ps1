<#
.SYNOPSIS
Compare one Blob endpoint IPv4 answer set with its intended private endpoint IP.
.EXAMPLE
./Compare-TRPrivateEndpointDns.ps1 -Name example.blob.core.windows.net -ExpectedIP 10.20.1.4
.EXAMPLE
./Compare-TRPrivateEndpointDns.ps1 -Name example.blob.core.windows.net -ExpectedIP 10.20.1.4 -Answers 10.20.1.4,10.20.1.5
.NOTES
Supply -Answers for offline analysis. Otherwise uses Windows Resolve-DnsName.
Use only where a single IP is intended. Mixed may be valid in multi-endpoint
designs. A match does not verify routing, authorization or application caches.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Name,
    [Parameter(Mandatory)][ipaddress]$ExpectedIP,
    [AllowEmptyCollection()][ipaddress[]]$Answers
)
if ($ExpectedIP.AddressFamily -ne 'InterNetwork') { throw 'ExpectedIP must be IPv4.' }
$source = 'Supplied'
$reason = $null
if (-not $PSBoundParameters.ContainsKey('Answers')) {
    $source = 'Windows DNS'
    try {
        $Answers = @(Resolve-DnsName -Name $Name -Type A -DnsOnly -ErrorAction Stop |
            Where-Object { $_.Type -eq 'A' -and $_.Section -eq 'Answer' } |
            Select-Object -ExpandProperty IPAddress)
    } catch {
        $reason = $_.Exception.Message
        $Answers = @()
    }
}
$values = @(foreach ($ip in $Answers) {
    if ($ip.AddressFamily -ne 'InterNetwork') { throw 'Answers must be IPv4.' }
    $ip.IPAddressToString
})
$unique = @($values | Sort-Object -Unique)
$state = if ($reason) { 'LookupError' }
elseif (!$unique.Count) { 'NoARecord' }
elseif ($unique -notcontains $ExpectedIP.IPAddressToString) { 'Unexpected' }
elseif ($unique.Count -gt 1) { 'Mixed' }
else { 'Match' }
[pscustomobject]@{
    Name = $Name
    Source = $source
    Expected = $ExpectedIP.IPAddressToString
    Observed = $unique -join ', '
    State = $state
    Detail = $reason
}
