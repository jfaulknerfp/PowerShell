#Requires -RunAsAdministrator

[CmdletBinding()]
param()

$ProgressPreference = 'SilentlyContinue'
$ErrorActionPreference = 'Stop'
$AppPattern = '*Clipchamp*'
$RemovedSomething = $false

Write-Output '[Intune.Remediations.InboxApps.Clipchamp.Remove] Running ClipChamp Remediation script... '
Write-Output 'Checking for Microsoft Clipchamp...'

# ---------------------------------------------------------------------------
# Remove Clipchamp registrations from existing users
# ---------------------------------------------------------------------------

$InstalledPackages = @(
    Get-AppxPackage -AllUsers |
        Where-Object {
            $_.Name -like $AppPattern -or
            $_.PackageFamilyName -like $AppPattern
        }
)

foreach ($Package in $InstalledPackages) {
    try {
        Write-Output "Removing installed package: $($Package.PackageFullName)"

        Remove-AppxPackage `
            -Package $Package.PackageFullName `
            -AllUsers `
            -ErrorAction Stop

        $RemovedSomething = $true
    }
    catch {
        Write-Warning (
            "Unable to remove installed package '{0}': {1}" -f
            $Package.PackageFullName,
            $_.Exception.Message
        )
    }
}

# ---------------------------------------------------------------------------
# Remove Clipchamp provisioning for future user profiles
# ---------------------------------------------------------------------------

$ProvisionedPackages = @(
    Get-AppxProvisionedPackage -Online |
        Where-Object {
            $_.DisplayName -like $AppPattern
        }
)

foreach ($Package in $ProvisionedPackages) {
    try {
        Write-Output "Removing provisioned package: $($Package.PackageName)"

        Remove-AppxProvisionedPackage `
            -Online `
            -PackageName $Package.PackageName `
            -AllUsers `
            -ErrorAction Stop

        $RemovedSomething = $true
    }
    catch {
        Write-Warning (
            "Unable to remove provisioned package '{0}': {1}" -f
            $Package.PackageName,
            $_.Exception.Message
        )
    }
}

# ---------------------------------------------------------------------------
# Verify
# ---------------------------------------------------------------------------

$RemainingInstalled = @(
    Get-AppxPackage -AllUsers |
        Where-Object {
            $_.Name -like $AppPattern -or
            $_.PackageFamilyName -like $AppPattern
        }
)

$RemainingProvisioned = @(
    Get-AppxProvisionedPackage -Online |
        Where-Object {
            $_.DisplayName -like $AppPattern
        }
)

if ($RemainingInstalled.Count -eq 0 -and $RemainingProvisioned.Count -eq 0) {
    if ($RemovedSomething) {
        Write-Output 'Microsoft Clipchamp was successfully removed.'
    }
    else {
        Write-Output 'Microsoft Clipchamp is not installed or provisioned.'
    }

    exit 0
}

Write-Warning 'Microsoft Clipchamp is still present after remediation.'

foreach ($Package in $RemainingInstalled) {
    Write-Warning "Installed package remains: $($Package.PackageFullName)"
}

foreach ($Package in $RemainingProvisioned) {
    Write-Warning "Provisioned package remains: $($Package.PackageName)"
}

exit 1
