$ProgressPreference = 'SilentlyContinue'
Write-Output '[Intune.Remediations.InboxApps.Clipchamp.Remove] Running Microsoft ClipChamp detection script, please wait...'

$Installed = @(
    Get-AppxPackage -AllUsers '*Clipchamp*'
)

$Provisioned = @(
    Get-AppxProvisionedPackage -Online |
        Where-Object { $_.DisplayName -like '*Clipchamp*' }
)

if ($Installed.Count -gt 0 -or $Provisioned.Count -gt 0) {
    Write-Output 'Microsoft Clipchamp is installed or provisioned.'
    exit 1
}

Write-Output 'Microsoft Clipchamp is not installed or provisioned.'
exit 0
