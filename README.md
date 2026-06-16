# AD Helpdesk Automation Tool — PowerShell

A PowerShell-based menu-driven tool that automates the most common Active Directory tasks a helpdesk analyst performs daily — built and tested on a Windows Server 2019 domain controller deployed in Microsoft Azure.

This project was built to demonstrate hands-on Active Directory administration skills in a real domain environment, directly mirroring the workflows used at helpdesk roles across Northern Virginia's federal contractor market.

---

## Project overview

- **Language:** PowerShell
- **Environment:** Windows Server 2019 Domain Controller (Azure VM)
- **Domain:** Active Directory Domain Services (AD DS)
- **Tools:** PowerShell ISE, Active Directory Module

---

## What this project demonstrates

- Creating and managing Active Directory user accounts via PowerShell
- Resetting passwords and enforcing password change at next logon
- Unlocking locked out accounts — one of the most common tier 1 helpdesk tasks
- Enabling and disabling accounts for onboarding and offboarding workflows
- Checking full user status — enabled state, lockout status, password expiry, last logon
- Viewing and managing group membership
- Running all of the above through a clean interactive menu — no manual AD console required

---

## How it works

### 1. Launching the tool

Running the script opens a menu-driven interface with 9 helpdesk functions. The tool imports the ActiveDirectory PowerShell module and connects directly to the domain.

![Main Menu](01-main-menu.png)

### 2. Listing all users

Option 9 pulls a full list of all AD users showing name, username, department, title, and enabled status — giving a quick snapshot of the directory.

![List All Users](02-list-all-users.png)

### 3. Creating a new user

Option 1 walks through creating a new user — first name, last name, username, temporary password, department, and job title. The account is created with `ChangePasswordAtLogon` set to true, forcing a password reset on first login exactly as real helpdesk onboarding procedures require.

![Create User](03-create-user.png)

### 4. Checking user status

Option 6 pulls full details on any user — enabled state, lockout status, password expiry, last logon date, department, and title. This is the first thing a helpdesk analyst checks when a user calls in with a login issue.

![Check User Status](04-check-user-status.png)

### 5. Resetting a password

Option 2 resets a user's password and forces a change at next logon — the standard procedure for password reset tickets.

![Password Reset](05-password-reset.png)

### 6. Disabling an account

Option 4 disables a user account — used for offboarding, suspicious activity, or policy violations.

![Disable Account](06-disable-account.png)

### 7. Verifying account is disabled

Running a status check immediately after confirms the account Enabled field changed to False — a full audit trail of the action.

![Verify Disabled](07-verify-disabled.png)

### 8. Re-enabling an account

Option 5 re-enables a disabled account — used when accounts are restored after offboarding reversal or investigation clearance.

![Enable Account](08-enable-account.png)

### 9. Checking group membership

Option 7 lists all groups a user belongs to — useful for diagnosing permission issues or verifying role assignments.

![Group Membership](09-group-membership.png)

### 10. Adding a user to a group

Option 8 adds a user to any AD group by name — handling access requests without needing to open the AD console.

![Add to Group](10-add-to-group.png)

### 11. Verifying group membership

A follow-up check confirms the user now appears in the new group — closing the loop on the access request ticket.

![Verify Group Membership](11-verify-group-membership.png)

---

## How to run

```powershell
# Must be run on a domain-joined machine with AD DS role installed
# Run PowerShell as Administrator

.\ad_helpdesk_tool.ps1
```

---
## Full source code

```powershell
# AD Helpdesk Automation Tool
# Automates common Active Directory helpdesk tasks

Import-Module ActiveDirectory

function Show-Menu {
    Clear-Host
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "   AD Helpdesk Automation Tool" -ForegroundColor Cyan
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "  1. Create New User"
    Write-Host "  2. Reset User Password"
    Write-Host "  3. Unlock User Account"
    Write-Host "  4. Disable User Account"
    Write-Host "  5. Enable User Account"
    Write-Host "  6. Check User Status"
    Write-Host "  7. Show User Group Membership"
    Write-Host "  8. Add User to Group"
    Write-Host "  9. List All Users"
    Write-Host "  0. Exit"
    Write-Host "======================================"
}

function Create-NewUser {
    Write-Host "`n--- Create New User ---" -ForegroundColor Yellow
    $firstName  = Read-Host "First Name"
    $lastName   = Read-Host "Last Name"
    $username   = Read-Host "Username (SamAccountName)"
    $password   = Read-Host "Temporary Password" -AsSecureString
    $department = Read-Host "Department"
    $title      = Read-Host "Job Title"

    try {
        New-ADUser `
            -Name "$firstName $lastName" `
            -GivenName $firstName `
            -Surname $lastName `
            -SamAccountName $username `
            -UserPrincipalName "$username@$env:USERDNSDOMAIN" `
            -Department $department `
            -Title $title `
            -AccountPassword $password `
            -ChangePasswordAtLogon $true `
            -Enabled $true

        Write-Host "`nUser '$username' created successfully!" -ForegroundColor Green
    } catch {
        Write-Host "`nError: $_" -ForegroundColor Red
    }
}

function Reset-UserPassword {
    Write-Host "`n--- Reset User Password ---" -ForegroundColor Yellow
    $username = Read-Host "Enter Username"
    $newPassword = Read-Host "Enter New Temporary Password" -AsSecureString

    try {
        Set-ADAccountPassword -Identity $username -NewPassword $newPassword -Reset
        Set-ADUser -Identity $username -ChangePasswordAtLogon $true
        Write-Host "`nPassword reset for '$username'. User must change at next login." -ForegroundColor Green
    } catch {
        Write-Host "`nError: $_" -ForegroundColor Red
    }
}

function Unlock-UserAccount {
    Write-Host "`n--- Unlock User Account ---" -ForegroundColor Yellow
    $username = Read-Host "Enter Username"

    try {
        Unlock-ADAccount -Identity $username
        Write-Host "`nAccount '$username' unlocked successfully!" -ForegroundColor Green
    } catch {
        Write-Host "`nError: $_" -ForegroundColor Red
    }
}

function Disable-UserAccount {
    Write-Host "`n--- Disable User Account ---" -ForegroundColor Yellow
    $username = Read-Host "Enter Username"

    try {
        Disable-ADAccount -Identity $username
        Write-Host "`nAccount '$username' has been disabled." -ForegroundColor Green
    } catch {
        Write-Host "`nError: $_" -ForegroundColor Red
    }
}

function Enable-UserAccount {
    Write-Host "`n--- Enable User Account ---" -ForegroundColor Yellow
    $username = Read-Host "Enter Username"

    try {
        Enable-ADAccount -Identity $username
        Write-Host "`nAccount '$username' has been enabled." -ForegroundColor Green
    } catch {
        Write-Host "`nError: $_" -ForegroundColor Red
    }
}

function Check-UserStatus {
    Write-Host "`n--- Check User Status ---" -ForegroundColor Yellow
    $username = Read-Host "Enter Username"

    try {
        $user = Get-ADUser -Identity $username -Properties LockedOut, PasswordExpired, PasswordLastSet, LastLogonDate, Department, Title, Enabled

        Write-Host "`n--- User Details ---" -ForegroundColor Cyan
        Write-Host "Name            : $($user.Name)"
        Write-Host "Username        : $($user.SamAccountName)"
        Write-Host "Department      : $($user.Department)"
        Write-Host "Title           : $($user.Title)"
        Write-Host "Enabled         : $($user.Enabled)"
        Write-Host "Locked Out      : $($user.LockedOut)"
        Write-Host "Password Expired: $($user.PasswordExpired)"
        Write-Host "Password Last Set: $($user.PasswordLastSet)"
        Write-Host "Last Logon      : $($user.LastLogonDate)"
    } catch {
        Write-Host "`nError: $_" -ForegroundColor Red
    }
}

function Show-UserGroups {
    Write-Host "`n--- User Group Membership ---" -ForegroundColor Yellow
    $username = Read-Host "Enter Username"

    try {
        $groups = Get-ADPrincipalGroupMembership -Identity $username | Select-Object Name
        Write-Host "`nGroups for '$username':" -ForegroundColor Cyan
        $groups | Format-Table -AutoSize
    } catch {
        Write-Host "`nError: $_" -ForegroundColor Red
    }
}

function Add-UserToGroup {
    Write-Host "`n--- Add User to Group ---" -ForegroundColor Yellow
    $username  = Read-Host "Enter Username"
    $groupName = Read-Host "Enter Group Name"

    try {
        Add-ADGroupMember -Identity $groupName -Members $username
        Write-Host "`nUser '$username' added to group '$groupName' successfully!" -ForegroundColor Green
    } catch {
        Write-Host "`nError: $_" -ForegroundColor Red
    }
}

function List-AllUsers {
    Write-Host "`n--- All AD Users ---" -ForegroundColor Yellow
    Get-ADUser -Filter * -Properties Department, Title, Enabled | `
        Select-Object Name, SamAccountName, Department, Title, Enabled | `
        Format-Table -AutoSize
}

# Main Loop
do {
    Show-Menu
    $choice = Read-Host "`nSelect an option"

    switch ($choice) {
        "1" { Create-NewUser }
        "2" { Reset-UserPassword }
        "3" { Unlock-UserAccount }
        "4" { Disable-UserAccount }
        "5" { Enable-UserAccount }
        "6" { Check-UserStatus }
        "7" { Show-UserGroups }
        "8" { Add-UserToGroup }
        "9" { List-AllUsers }
        "0" { Write-Host "Exiting..." -ForegroundColor Cyan }
        default { Write-Host "Invalid option. Try again." -ForegroundColor Red }
    }

    if ($choice -ne "0") {
        Read-Host "`nPress Enter to return to menu"
    }

} while ($choice -ne "0")
```
## Key takeaways

Every function in this tool maps directly to a real helpdesk ticket type — password resets, account unlocks, onboarding, offboarding, and access requests make up the majority of tier 1 helpdesk work in any organization. Building this tool gave me hands-on experience with the ActiveDirectory PowerShell module and reinforced how AD operations work at the command level, not just through the GUI. Combined with the [Active Directory Home Lab](https://github.com/Ghummun/active-directory-home-lab), this project covers both building an AD environment from scratch and automating the day-to-day work that happens inside it.

---

## Tools used

- PowerShell 5.1
- Windows Server 2019
- Active Directory Domain Services
- Microsoft Azure (Free Tier)
- PowerShell ISE
