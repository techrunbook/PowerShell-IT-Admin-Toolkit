<#
.SYNOPSIS
Calculate throughput and file rate from a completed SMB copy sample.
.EXAMPLE
./Measure-TRCopySample.ps1 -BytesCopied 1073741824 -FilesCopied 16384 -ElapsedSeconds 128
.NOTES
Use successful payload counts and wall time from the same run. Exclude skipped
files. Retain failed runs separately. This does not measure network utilization.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateRange(0,9223372036854775807)][long]$BytesCopied,
    [Parameter(Mandatory)][ValidateRange(1,9223372036854775807)][long]$FilesCopied,
    [Parameter(Mandatory)][decimal]$ElapsedSeconds
)
if ($ElapsedSeconds -le 0) { throw 'ElapsedSeconds must be positive.' }
[pscustomobject]@{
    BytesCopied = $BytesCopied
    FilesCopied = $FilesCopied
    ElapsedSeconds = $ElapsedSeconds
    MiBPerSecond = $BytesCopied / [double]$ElapsedSeconds / 1MB
    FilesPerSecond = $FilesCopied / [double]$ElapsedSeconds
    MeanKiBPerFile = $BytesCopied / [double]$FilesCopied / 1KB
}
