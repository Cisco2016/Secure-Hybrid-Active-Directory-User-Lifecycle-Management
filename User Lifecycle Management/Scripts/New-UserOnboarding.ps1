
param(
    [Parameter(Mandatory=$true)]
    [string]$CsvPath
)

Import-Module ActiveDirectory

function Generate-SecurePassword {
    
    $lowercase = "abcdefghijklmnopqrstuvwxyz"
    $uppercase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    $numbers = "0123456789"
    $symbols = "!@#$%&*"
    
    do {
        $passwordChars = @()
        
        $passwordChars += $lowercase[(Get-Random -Maximum $lowercase.Length)]
        $passwordChars += $uppercase[(Get-Random -Maximum $uppercase.Length)]
        $passwordChars += $numbers[(Get-Random -Maximum $numbers.Length)]
        $passwordChars += $symbols[(Get-Random -Maximum $symbols.Length)]
        
        $allChars = $lowercase + $uppercase + $numbers + $symbols
        for ($i = $passwordChars.Length; $i -lt 12; $i++) {
            $passwordChars += $allChars[(Get-Random -Maximum $allChars.Length)]
        }
        
        $password = ($passwordChars | Sort-Object {Get-Random}) -join ''
        
        $hasLower = $password -cmatch '[a-z]'
        $hasUpper = $password -cmatch '[A-Z]'
        $hasDigit = $password -match '\d'
        $hasSpecial = $password -match '[^a-zA-Z0-9]'
        $complexityCount = @($hasLower, $hasUpper, $hasDigit, $hasSpecial).Where({$_}).Count
        
    } while ($complexityCount -lt 3 -or $password.Length -lt 7)
    
    return $password
}

function New-ADUserWithProfile {
    param(
        [string]$FirstName,
        [string]$LastName,
        [string]$Department,
        [string]$JobTitle,
        [string]$Manager
    )
    
    $DisplayName = "$FirstName $LastName"
    $SamAccountName = ($FirstName[0] + $LastName).ToLower()
    $UserPrincipalName = "$SamAccountName@server.local"
    $Email = "$SamAccountName@server.co.zm"
    
    $PlainPassword = Generate-SecurePassword
    $SecurePassword = ConvertTo-SecureString $PlainPassword -AsPlainText -Force
    
    $HomeDirectory = "\\$env:COMPUTERNAME\Home$\$SamAccountName"
    $HomeDrive = "H:"
    
    try {
        Write-Host "Creating user: $DisplayName" -ForegroundColor Yellow
        
        New-ADUser `
            -Name $DisplayName `
            -GivenName $FirstName `
            -Surname $LastName `
            -SamAccountName $SamAccountName `
            -UserPrincipalName $UserPrincipalName `
            -DisplayName $DisplayName `
            -Email $Email `
            -Department $Department `
            -Title $JobTitle `
            -Path "OU=SERVER_Users,DC=server,DC=local" `
            -AccountPassword $SecurePassword `
            -Enabled $true `
            -HomeDirectory $HomeDirectory `
            -HomeDrive $HomeDrive `
            -ChangePasswordAtLogon $true
        
        Write-Host "✓ User account created: $SamAccountName" -ForegroundColor Green
        Write-Host "✓ Temporary password: $PlainPassword" -ForegroundColor Yellow
        
        $DepartmentGroup = "$($Department)_Dept"
        Add-ADGroupMember -Identity $DepartmentGroup -Members $SamAccountName
        Add-ADGroupMember -Identity "Domain_Users" -Members $SamAccountName
        
        Write-Host "✓ Added to groups: $DepartmentGroup, Domain_Users" -ForegroundColor Green
        
        if ($Manager) {
            Set-ADUser -Identity $SamAccountName -Manager $Manager
            Write-Host "✓ Manager set to: $Manager" -ForegroundColor Green
        }
        
        $HomePath = "C:\HomeDirectories\$SamAccountName"
        New-Item -ItemType Directory -Path $HomePath -Force
        
        $ACL = Get-Acl $HomePath
        $AccessRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            "SERVER\$SamAccountName", 
            "FullControl", 
            "ContainerInherit,ObjectInherit", 
            "None", 
            "Allow"
        )
        $ACL.SetAccessRule($AccessRule)
        Set-Acl -Path $HomePath -AclObject $ACL
        
        Write-Host "✓ Home directory created and permissions set" -ForegroundColor Green
        
        $LogEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - Created user: $SamAccountName (Department: $Department)"
        Add-Content -Path "C:\Scripts\UserCreation.log" -Value $LogEntry
        
        return @{
            Username = $SamAccountName
            DisplayName = $DisplayName
            TempPassword = $PlainPassword
            Status = "Success"
        }
    }
    catch {
        Write-Host "✗ Error creating user: $($_.Exception.Message)" -ForegroundColor Red
        return @{
            Username = $SamAccountName
            Status = "Failed"
            Error = $_.Exception.Message
        }
    }
}

try {
    Write-Host "=== SERVER User Onboarding Automation ===" -ForegroundColor Cyan
    Write-Host "Domain Password Policy: Min 7 chars, 3/4 complexity types" -ForegroundColor White
    Write-Host "Starting user creation process..." -ForegroundColor White
    
    # Read CSV file
    $Users = Import-Csv -Path $CsvPath
    $Results = @()
    
    foreach ($User in $Users) {
        $Result = New-ADUserWithProfile `
            -FirstName $User.FirstName `
            -LastName $User.LastName `
            -Department $User.Department `
            -JobTitle $User.JobTitle `
            -Manager $User.Manager
        
        $Results += $Result
    }
    
    # Generate summary report
    Write-Host "`n=== PROCESSING SUMMARY ===" -ForegroundColor Cyan
    $SuccessCount = ($Results | Where-Object { $_.Status -eq "Success" }).Count
    $FailedCount = ($Results | Where-Object { $_.Status -eq "Failed" }).Count
    
    Write-Host "Successfully created: $SuccessCount users" -ForegroundColor Green
    Write-Host "Failed: $FailedCount users" -ForegroundColor Red
    
    # Export results to CSV
    $Results | Export-Csv -Path "C:\Scripts\Onboarding_Results_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv" -NoTypeInformation
    
    Write-Host "`nProcess completed. Results exported to CSV." -ForegroundColor Cyan
    
} catch {
    Write-Host "Critical error: $($_.Exception.Message)" -ForegroundColor Red
}