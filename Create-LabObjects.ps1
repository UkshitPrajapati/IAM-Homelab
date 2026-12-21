# Creates the OUs, users and groups for the IAM homelab (iamlab.local)
# Run on DC01 in PowerShell as admin. You will be asked for the user password.

$d = "DC=iamlab,DC=local"

# OUs (the Corporate OU was created first in ADUC)
"Users","Groups","Computers","Service Accounts" | % { New-ADOrganizationalUnit -Name $_ -Path "OU=Corporate,$d" }
New-ADOrganizationalUnit -Name "IT" -Path $d
"IT-Users","IT-Groups" | % { New-ADOrganizationalUnit -Name $_ -Path "OU=IT,$d" }
New-ADOrganizationalUnit -Name "Disabled Accounts" -Path $d

# Users
$pw = Read-Host "Lab password" -AsSecureString
$users = "Raj Patel","Sarah Chen","Priya Sharma","David Lee","Maria Garcia","James Wilson","Aisha Khan","Tom Brown","Nina Rossi","Omar Ali"
$users | % {
    $f,$l = $_ -split " "
    $u = ($f.Substring(0,1)+$l).ToLower()
    New-ADUser -Name $_ -GivenName $f -Surname $l -SamAccountName $u -UserPrincipalName "$u@iamlab.local" `
        -Path "OU=Users,OU=Corporate,$d" -AccountPassword $pw -Enabled $true -PasswordNeverExpires $true
}

# Security groups
"SG-IAM-Admins","SG-Cloud-Admins","SG-Helpdesk","SG-VPN-Users","SG-MFA-Enforced" | % {
    New-ADGroup -Name $_ -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=Corporate,$d"
}

# Group membership
Add-ADGroupMember "SG-IAM-Admins" -Members rpatel,schen
Add-ADGroupMember "SG-Cloud-Admins" -Members psharma,dlee
