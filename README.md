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

## Key takeaways

Every function in this tool maps directly to a real helpdesk ticket type — password resets, account unlocks, onboarding, offboarding, and access requests make up the majority of tier 1 helpdesk work in any organization. Building this tool gave me hands-on experience with the ActiveDirectory PowerShell module and reinforced how AD operations work at the command level, not just through the GUI. Combined with the [Active Directory Home Lab](https://github.com/Ghummun/active-directory-home-lab), this project covers both building an AD environment from scratch and automating the day-to-day work that happens inside it.

---

## Tools used

- PowerShell 5.1
- Windows Server 2019
- Active Directory Domain Services
- Microsoft Azure (Free Tier)
- PowerShell ISE
