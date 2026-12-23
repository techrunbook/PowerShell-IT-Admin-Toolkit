# How old is the latest usable recovery point?

The alert report answers which alerts are active. This check answers how much time separates the recovery point from the assessment. It runs offline with Windows PowerShell 5.1 or PowerShell 7. Supply the timestamp yourself after checking the Recovery workspace. Use the newest usable point for one workload and one copy.

From the toolkit root, run the tests and then the example.

```powershell
./MABS/Test-TRRecoveryPointAge.ps1
./MABS/Get-TRRecoveryPointAge.ps1 -Workload VM01 -Copy Local -RpoMinutes 240 -Point '2026-12-23T08:00:00Z' -AsOf '2026-12-23T14:00:00Z'
```

The expected status is OverRPO. AgeSeconds is 21600 and OverBySeconds is 7200. Exactly 240 minutes counts as WithinRPO. One second more counts as OverRPO. Omit AsOf to use current UTC. Both time inputs need an explicit offset or Z.

For a confirmed absence of online points, use a separate check with that copy’s own objective.

```powershell
./MABS/Get-TRRecoveryPointAge.ps1 -Workload VM01 -Copy Online -RpoMinutes 1440 -Missing
```

A missing point has no numeric age. If the inventory failed, investigate that failure before classifying the copy. The script measures age only. It cannot establish application consistency or prove that a restore will succeed.

[Investigate a missing or stale MABS recovery point](https://techrunbook.in/articles/mabs-recovery-point-troubleshooting.html)
