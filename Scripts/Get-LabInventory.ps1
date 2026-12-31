# Prepared by Nisar Muhammad
# Read-only inventory. Run on an authorized Windows lab guest.
[CmdletBinding()]
param([string[]]$ServiceName = @('EventLog', 'Schedule'))

$os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
$disks = Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction Stop
$serviceReport = foreach ($name in $ServiceName) {
    try {
        Get-Service -Name $name -ErrorAction Stop | Select-Object Name, Status
    }
    catch {
        Write-Warning ('Could not read service {0}: {1}' -f $name, $_.Exception.Message)
    }
}
[pscustomobject]@{
    CollectedAt = (Get-Date).ToString('o')
    OperatingSystem = $os.Caption
    Version = $os.Version
    Disks = @($disks | Select-Object DeviceID, FreeSpace, Size)
    Services = @($serviceReport)
}
