# PowerShell IT Admin Toolkit

Practical PowerShell scripts for IT infrastructure administration, monitoring and troubleshooting.

This repository provides scripts for:

- Windows Server
- VMware
- Hyper-V
- Azure
- Microsoft Azure Backup Server (MABS)
- Infrastructure automation

## Read-only infrastructure reports

Run from the repository root in a PowerShell session with the listed commands available. Use a lab first. The reports return objects to the pipeline and leave infrastructure unchanged.

| Question | Script | Requirements |
| --- | --- | --- |
| Which fixed drives have less than 15% free? | [Disk headroom](Windows-Server/Get-TRDiskHeadroom.ps1) | Windows and local CIM access |
| Which vSphere snapshots are older than seven days? | [Snapshot age](VMware/Get-TROldSnapshot.ps1) | VMware PowerCLI and one connected VIServer object |
| Which checkpoints are older than seven days on this host? | [Checkpoint age](Hyper-V/Get-TRCheckpointAge.ps1) | Hyper-V module and local host read access |
| Which VMs are running in a specific subscription? | [VM power states](Azure/Get-TRVmPowerState.ps1) | Az.Accounts and Az.Compute with an active context |
| What active alerts does the backup server report? | [Backup alerts](MABS/Get-TRBackupAlert.ps1) | MABS management shell with Get-DPMAlert |
| Is the latest recovery point within its time objective? | [Recovery point age](MABS/RecoveryPointAge.md) | PowerShell 5.1+, timestamp and copy-specific objective |

Run each example separately in the appropriate shell. Replace the example host and subscription values. For PowerCLI, pass the connection object returned by Connect-VIServer.

```powershell
./Windows-Server/Get-TRDiskHeadroom.ps1 -MinimumFreePercent 20 |
    Where-Object { $_.State -ne 'OK' }

./VMware/Get-TROldSnapshot.ps1 -Server $vc -Days 7

./Hyper-V/Get-TRCheckpointAge.ps1 -Days 14

./Azure/Get-TRVmPowerState.ps1 -SubscriptionId '00000000-0000-0000-0000-000000000000'

./MABS/Get-TRBackupAlert.ps1 -Server 'backup.example.com' -Verbose
```

Age filters use elapsed time in UTC. A snapshot exactly seven days old is excluded at the seven-day threshold. Check backup ownership before considering cleanup. A successful empty report means no matching items were visible to that account. If a query fails, discard any partial output. An empty alert list alone cannot verify restore readiness.

See the [PowerCLI snapshot reporting walkthrough](https://techrunbook.in/articles/vmware-powercli-find-old-snapshots.html) for CSV export and the [VMware datastore troubleshooting guide](https://techrunbook.in/articles/vmware-datastore-full-troubleshooting.html) for other causes of storage growth.

## TechRunbook

Detailed troubleshooting guides, infrastructure runbooks and practical IT administration resources are available at:

https://techrunbook.in/

## Technology Areas

### Windows Server

PowerShell scripts for server health, services, networking, ports, event logs and administration.

Documentation:
https://techrunbook.in/technologies.html

### VMware

PowerShell and PowerCLI resources for VMware vSphere, ESXi, vCenter, networking, storage and virtual machines.

Documentation:
https://techrunbook.in/technologies.html

### Hyper-V

Scripts and troubleshooting resources for Hyper-V networking, virtual machines, Live Migration, CSV and Failover Clustering.

Documentation:
https://techrunbook.in/technologies.html

### Azure

PowerShell resources for Azure virtual machines, networking, storage and infrastructure troubleshooting.

Documentation:
https://techrunbook.in/technologies.html

### MABS

PowerShell resources for Microsoft Azure Backup Server monitoring, backup jobs, recovery points and protection groups.

Documentation:
https://techrunbook.in/technologies.html

## Scripts

The repository contains scripts organized by technology:

- `Windows-Server/`
- `VMware/`
- `Hyper-V/`
- `Azure/`
- `MABS/`
- `Scripts/`

## Documentation

For detailed troubleshooting procedures and step-by-step infrastructure runbooks:

https://techrunbook.in/blog.html

## Contributing

Suggestions, improvements and additional infrastructure scripts are welcome.

## Disclaimer

Test scripts in a non-production environment before using them in production.
