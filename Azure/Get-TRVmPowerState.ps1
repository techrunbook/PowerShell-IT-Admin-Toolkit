#requires -Version 5.1
[CmdletBinding()]
param([Parameter(Mandatory)][guid]$SubscriptionId)

$context = Get-AzContext -ErrorAction Stop
if (-not $context -or $context.Subscription.Id -ne $SubscriptionId.ToString()) {
    throw 'Select the requested Azure subscription before running this report.'
}
Get-AzVM -Status -DefaultProfile $context -ErrorAction Stop |
    ForEach-Object {
        $power = $_.PowerState
        if (-not $power) {
            $power = ($_.Statuses | Where-Object { $_.Code -like 'PowerState/*' } |
                Select-Object -First 1).Code
        }
        [pscustomobject]@{
            SubscriptionId = $SubscriptionId
            ResourceGroup = $_.ResourceGroupName
            VM = $_.Name
            PowerState = if ($power) { $power } else { 'Unknown' }
        }
    }
