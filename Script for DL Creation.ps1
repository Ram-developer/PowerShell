$DL_Name = "Enter the DL name with no space" // Ex: DL_Testing_Team
$Owner = @("owneremail1@domain.com", "owneremail2@domain.com")
$Ticket_No = "RITM10010012"

$i = 1
$members = Import-Csv "C:\Users\RAMPRASAD\OneDrive - RAM\Powershell Script\DL\MemberList\Members.csv" //CSV path

New-DistributionGroup -Name $DL_Name -Type "Security" -MemberJoinRestriction ApprovalRequire -RequireSenderAuthenticationEnabled `
 $false -PrimarySmtpAddress "$DL_Name@domain.com" -Description "Create new distribution list- $Ticket_No" `
 -ManagedBy $Owner

#Add Additional Alias
Set-DistributionGroup -Identity $DL_Name -EmailAddresses @{Add="smtp:$DL_Name@domain.com"} //Add extra smtp. You can add/remove this line as per requirement.

 Write-Host "DL has been created: $DL_Name"
 Write-Host "============================================================="
 Write-Host "Member addition is in progress...."
 Write-Host ""

Set-DistributionGroup $DL_Name -ManagedBy @{Add="AdminAccount@domain.com"} -BypassSecurityGroupManagerCheck 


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

Set-DistributionGroup $DL_Name -ManagedBy @{Remove="AdminAccount@domain.com"} -BypassSecurityGroupManagerCheck

$TotalMembers = (Get-DistributionGroupMember -Identity $DL_Name).Count #Member count of a DL
Write-Host "========================"
Write-Host "Total members added: $TotalMembers"
Write-Host "========================"
