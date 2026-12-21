# IAM Homelab - Hybrid Identity with Active Directory and Entra ID

I built this lab to get hands-on with hybrid identity: an on-prem style Active Directory domain synced to Microsoft Entra ID, with Conditional Access, MFA and self-service password reset on top.

**In plain words:** I built a small company setup where employee accounts live on a Windows server, get copied to Microsoft's cloud automatically, and are protected with multi-factor authentication (MFA) and login rules. This is how a lot of real companies manage their users.

![Architecture](IAM-Homelab-Architecture.png)

## What I set up

**Active Directory (DC01, Azure VM, Windows Server 2022)**

*DC01 is the main server, called a domain controller. It stores all the user accounts, groups and password rules.*

- Promoted DC01 to a domain controller for `iamlab.local` (AD DS + DNS)
- OU structure: Corporate (Users, Groups, Computers, Service Accounts), IT (IT-Users, IT-Groups), Disabled Accounts
- 10 test users and 5 security groups, created with PowerShell ([Create-LabObjects.ps1](Create-LabObjects.ps1), a script that creates all the folders, users and groups automatically instead of clicking through each one)
- GPO "Password Policy - Corporate": minimum 12 characters, complexity on, 90 day max age

**Microsoft Entra Connect**

*The tool that copies users from the server to Microsoft's cloud.*

- Installed on DC01 with express settings (Password Hash Sync)
- All 10 users synced to Entra ID

**Entra ID security**

*Rules for how users can sign in to the cloud.*

- Activated the Entra ID P2 trial
- Conditional Access: Require MFA for all users (admin accounts excluded as break-glass)
- Conditional Access: Block legacy authentication
- SSPR enabled for all users (Authenticator app and email)

## Screenshots

**Active Directory users and OUs**
![AD users](01-ad-users-and-ous.png)

**Security groups**
![Groups](02-ad-security-groups.png)

**Password policy GPO**
![GPO](04-gpo-password-policy.png)

**Entra Connect sync working**
![Sync](05-entra-connect-sync-success.png)

**Users synced to Entra ID**
![Synced users](06-entra-synced-users.png)

**Conditional Access policies (both On)**
![CA policies](09-conditional-access-policies-on.png)

**SSPR authentication methods**
![SSPR](11-sspr-authentication-methods.png)

## Things I learned / ran into
- `iamlab.local` can't be verified in Entra, so synced users got `@...onmicrosoft.com` sign-in names. In a real setup you'd add a routable UPN suffix first.
- The Connect Sync page in the Entra portal said "Not installed" even though sync was working. Synchronization Service Manager on the server showed the real status.
- Setting minimum password age to 90 days made Windows bump the max age to 91. Had to set min age to 0 to keep max at 90.
- SSPR for synced users only fully works with password writeback, which express settings doesn't turn on.
- I started the MFA policy in Report-only before switching it On, and excluded my admin accounts so I couldn't lock myself out.

## Tools
Azure, Windows Server 2022, Active Directory, Group Policy, PowerShell, Microsoft Entra Connect, Microsoft Entra ID, Conditional Access

Based on the IAM Homelab Guide from identityfrontline.com.
