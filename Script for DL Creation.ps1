
$DL_Name = "DL-SDZ_STO_DERU_QC_Experts"
$Owner = @("diana.nessel@sandoz.com", "roy.eylenstein@sandoz.com")
$Ticket_No = "RITM0332678"

$i = 1
$members = Import-Csv "C:\Users\MANDARAH\OneDrive - Sandoz\_Sandoz_ODB\Powershell Script\DL\MemberList\Members.csv"

New-DistributionGroup -Name $DL_Name -Type "Security" -MemberJoinRestriction ApprovalRequire -RequireSenderAuthenticationEnabled `
 $false -PrimarySmtpAddress "$DL_Name@sandoz.com" -Description "Create new distribution list- $Ticket_No" `
 -ManagedBy $Owner

#Add Additional Alias
Set-DistributionGroup -Identity $DL_Name -EmailAddresses @{Add="smtp:$DL_Name@sandoz.net"}

 Write-Host "DL has been created: $DL_Name"
 Write-Host "============================================================="
 Write-Host "Member addition is in progress...."
 Write-Host ""

Set-DistributionGroup $DL_Name -ManagedBy @{Add="ADM_MANDARAH@sandozcollab.onmicrosoft.com"} -BypassSecurityGroupManagerCheck 


foreach ($member in $members) {
    try {
        Add-DistributionGroupMember -Identity $DL_Name -Member $member.members -Confirm:$false -ErrorAction Stop
        Write-Host "$i : Successfully added $($member.members) to $DL_Name"
        $i = $i +1
    } catch {
        if ($_.Exception.Message -like "*couldn't be found*") {
            Write-Host "Member not exist: $($member.members)"
        } else {
            Write-Host "Failed to add $($member.members) to $DL_Name. Error: $_"
            Write-Host "------------------------------------"
        }
    }
}

Set-DistributionGroup $DL_Name -ManagedBy @{Remove="ADM_MANDARAH@sandozcollab.onmicrosoft.com"} -BypassSecurityGroupManagerCheck

$TotalMembers = (Get-DistributionGroupMember -Identity $DL_Name).Count #Member count of a DL
Write-Host "========================"
Write-Host "Total members added: $TotalMembers"
Write-Host "========================"