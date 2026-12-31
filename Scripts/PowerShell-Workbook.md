# PowerShell example workbook

Prepared by Nisar Muhammad

Use a disposable lab environment. The CSV export writes one file. Graph uses delegated read access in an authorized test tenant. Outputs below describe expected content and are not execution evidence.

## 01. Discover a command

**Prerequisites** — PowerShell 5.1 or later.

~~~powershell
Get-Command Get-Service
~~~

The Name and Source columns identify the cmdlet and module. Use the full cmdlet name in a runbook.

## 02. Read a help example

**Prerequisites** — PowerShell 5.1 or later.

~~~powershell
Get-Help Get-Service -Examples
~~~

If examples are missing, local help may be incomplete. Consult Microsoft Learn before running unfamiliar commands.

## 03. Inspect an object

**Prerequisites** — Windows PowerShell 5.1 or PowerShell 7 on Windows.

~~~powershell
Get-Service | Get-Member
~~~

Get-Member lists properties and methods. Name and Status are properties you can use in a report.

## 04. Find running services

**Prerequisites** — Windows.

~~~powershell
Get-Service | Where-Object Status -eq 'Running' | Select-Object Name, Status
~~~

The pipeline passes service objects to each command. The result contains only the selected columns.

## 05. Check one service

**Prerequisites** — Windows.

~~~powershell
Get-Service -Name EventLog | Select-Object Name, Status, StartType
~~~

Compare a known service with the expected state. A stopped service may be intentionally disabled.

## 06. Query OS information

**Prerequisites** — Windows with CIM cmdlets.

~~~powershell
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, LastBootUpTime
~~~

The returned operating system object provides a baseline for version and uptime questions.

## 07. Check RAM in GiB

**Prerequisites** — Windows with CIM cmdlets.

~~~powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Name, @{Name='RAMGiB';Expression={[math]::Round($_.TotalPhysicalMemory / 1GB,1)}}
~~~

The calculated property converts bytes to gibibytes. Compare with VM settings and the host allocation.

## 08. Report fixed-volume space

**Prerequisites** — Windows with CIM cmdlets.

~~~powershell
Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select-Object DeviceID, @{Name='FreeGiB';Expression={[math]::Round($_.FreeSpace / 1GB,1)}}
~~~

Each fixed logical volume has a drive letter and a free amount. This does not measure host storage used by a VHDX.

## 09. Inspect IP settings

**Prerequisites** — Windows with NetTCPIP module.

~~~powershell
Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway
~~~

Look for the interface attached to the intended lab network. A missing default route is expected in the initial private lab.

## 10. Inspect DNS assignment

**Prerequisites** — Windows with DnsClient module.

~~~powershell
Get-DnsClientServerAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, ServerAddresses
~~~

A domain client should point at the intended internal DNS service. Compare the active interface with the address plan.

## 11. Resolve the lab name

**Prerequisites** — DC01 online with intended A record.

~~~powershell
Resolve-DnsName fs01.corp.example.test -Server 10.77.10.10 -Type A
~~~

Expect 10.77.10.20 after creating the record. NXDOMAIN differs from a timeout.

## 12. Test SMB reachability

**Prerequisites** — FS01 available on the isolated lab network.

~~~powershell
Test-NetConnection fs01.corp.example.test -Port 445
~~~

TcpTestSucceeded verifies transport reachability at the time of the test. It does not prove share permissions.

## 13. Read recent system events

**Prerequisites** — Windows, with access to System log.

~~~powershell
Get-WinEvent -LogName System -MaxEvents 10 | Select-Object TimeCreated, Id, ProviderName, LevelDisplayName
~~~

Use timestamps and provider names to correlate events. An event alone does not establish the root cause.

## 14. Filter a log at the source

**Prerequisites** — Windows, with access to System log.

~~~powershell
Get-WinEvent -FilterHashtable @{LogName='System'; Level=2; StartTime=(Get-Date).AddHours(-6)} | Select-Object -First 10 TimeCreated, Id, ProviderName
~~~

Level 2 selects errors. No matching events can be a valid result.

## 15. Use variables and an array

**Prerequisites** — PowerShell 5.1 or later.

~~~powershell
$names = @('EventLog','Schedule'); Get-Service -Name $names | Select-Object Name, Status
~~~

An array supplies two service names. The stored values can be reused or passed as parameters.

## 16. Evaluate a disk threshold

**Prerequisites** — Windows with CIM cmdlets.

~~~powershell
$vol = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"; if ($vol -and $vol.FreeSpace -lt 10GB) { 'Review free space' } else { 'No C: threshold alert' }
~~~

Compare a numeric byte count with a threshold. Choose a realistic threshold and confirm the volume exists before relying on an alert.

## 17. Build a reusable report function

**Prerequisites** — Windows PowerShell.

~~~powershell
function Get-LabServiceState { param([Parameter(Mandatory)][string]$Name) Get-Service -Name $Name -ErrorAction Stop | Select-Object Name, Status }; Get-LabServiceState -Name EventLog
~~~

A named parameter makes the input explicit. ErrorAction Stop permits a caller to handle a missing service.

## 18. Catch a controlled error

**Prerequisites** — Windows PowerShell.

~~~powershell
try { Get-Service -Name 'NoSuchLabService' -ErrorAction Stop } catch { Write-Warning ("Service lookup failed: " + $_.Exception.Message) }
~~~

The simulated error reaches catch without modifying services. Use a timestamp in persistent logs.

## 19. Query Active Directory

**Prerequisites** — ActiveDirectory RSAT module, connected lab domain and directory read rights.

~~~powershell
Get-ADUser -Filter * -SearchBase 'OU=Lab Users,DC=corp,DC=example,DC=test' | Select-Object -First 10 SamAccountName, Enabled
~~~

Create the named OU before running the query. Output is intentionally restricted to two fields. Keep account data synthetic.

## 20. Export services safely

**Prerequisites** — Windows PowerShell, disposable folder with write permission.

~~~powershell
Get-Service | Select-Object Name, Status | Export-Csv -Path .\lab-services.csv -NoTypeInformation -NoClobber
~~~

Writes one lab file and refuses replacement. Preview with Import-Csv and remove only that file during cleanup.

## 21. Import and summarize a CSV

**Prerequisites** — Run the export example in the same disposable folder.

~~~powershell
Import-Csv .\lab-services.csv | Group-Object Status | Select-Object Name, Count
~~~

CSV fields are strings. The read-only command groups exported rows by service status.

## 22. Query the signed-in Graph profile

**Prerequisites** — Microsoft Graph Authentication module, authorized disposable tenant, delegated User.Read consent.

~~~powershell
Connect-MgGraph -Scopes 'User.Read' -ContextScope Process; Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/me'; Disconnect-MgGraph
~~~

The response contains basic profile data for the signed-in test user. Do not publish that response. Without a tenant, annotate a synthetic response offline.
