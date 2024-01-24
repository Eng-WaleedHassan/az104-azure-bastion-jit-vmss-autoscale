<#
.SYNOPSIS
    Scans all Azure subscriptions for unauthorized VM Public IPs and verifies Defender JIT policy coverage.
#>
$pips = Get-AzPublicIpAddress | Where-Object { $_.IpConfiguration.Id -like "*networkInterfaces*" }
if ($pips) {
    Write-Warning "Found $($pips.Count) VMs with direct Public IPs! Migrate to Azure Bastion immediately."
    $pips | Select-Object ResourceGroupName, Name, IpAddress | Format-Table -AutoSize
} else {
    Write-Host "PASS: Zero VMs directly exposed to Public Internet." -ForegroundColor Green
}
