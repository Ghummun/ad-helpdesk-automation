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