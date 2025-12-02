
param(
    [Parameter(Mandatory=$true)]
    [string]$Username,
    
    [Parameter(Mandatory=$false)]
    [string]$ForwardToManager,
    
    [Parameter(Mandatory=$false)]
    [switch]$ArchiveHomeDirectory
)


Import-Module ActiveDirectory

function Disable-UserAccount {
    param([string]$SamAccountName)
    
    try {
        Write-Host "Processing offboarding for user: $SamAccountName" -ForegroundColor Yellow
        
        # Get user details
        $User = Get-ADUser -Identity $SamAccountName -Properties MemberOf, Manager, Department, Enabled
        
        if (-not $User.Enabled) {
            Write-Host "User account $SamAccountName is already disabled." -ForegroundColor Yellow
            return
        }
        
        # Disable the account
        Disable-ADAccount -Identity $SamAccountName
        Write-Host "✓ Account disabled" -ForegroundColor Green
        
        # Remove from all groups except Domain Users
        $Groups = $User.MemberOf
        foreach ($Group in $Groups) {
            if ($Group -notlike "*Domain Users*") {
                try {
                    Remove-ADGroupMember -Identity $Group -Members $SamAccountName -Confirm:$false
                    Write-Host "✓ Removed from group: $($Group.Split(',')[0].Split('=')[1])" -ForegroundColor Green
                } catch {
                    Write-Host "! Could not remove from group: $($Group.Split(',')[0].Split('=')[1])" -ForegroundColor Yellow
                }
            }
        }
        
 
        try {
            Get-ADOrganizationalUnit -Identity "OU=Disabled_Users,DC=server,DC=local" -ErrorAction Stop
        } catch {
            New-ADOrganizationalUnit -Name "Disabled_Users" -Path "DC=server,DC=local"
            Write-Host "✓ Created Disabled_Users OU" -ForegroundColor Green
        }
        
        Move-ADObject -Identity $User.DistinguishedName -TargetPath "OU=Disabled_Users,DC=server,DC=local"
        Write-Host "✓ Moved to Disabled_Users OU" -ForegroundColor Green
        
        if ($ArchiveHomeDirectory) {
            $HomePath = "C:\HomeDirectories\$SamAccountName"
            $ArchivePath = "C:\HomeDirectories\Archived\$(Get-Date -Format 'yyyyMMdd')_$SamAccountName"
            
            if (Test-Path $HomePath) {
                Move-Item -Path $HomePath -Destination $ArchivePath -Force
                Write-Host "✓ Home directory archived to: $ArchivePath" -ForegroundColor Green
            }
        }
        
        Set-ADUser -Identity $SamAccountName -Description "Offboarded $(Get-Date -Format 'yyyy-MM-dd') - Forward to: $ForwardToManager"
        
        $LogEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - Offboarded user: $SamAccountName"
        Add-Content -Path "C:\Scripts\UserOffboarding.log" -Value $LogEntry
        
        Write-Host "✓ User $SamAccountName offboarding completed successfully" -ForegroundColor Green
        
    } catch {
        Write-Host "✗ Error during offboarding: $($_.Exception.Message)" -ForegroundColor Red
        throw
    }
}

try {
    Write-Host "=== SERVER User Offboarding Automation ===" -ForegroundColor Cyan
    
    $UserExists = Get-ADUser -Filter "SamAccountName -eq '$Username'" -ErrorAction SilentlyContinue
    
    if (-not $UserExists) {
        Write-Host "✗ User $Username not found in Active Directory" -ForegroundColor Red
        exit 1
    }
    
    $Confirmation = Read-Host "Are you sure you want to disable user '$Username'? (yes/no)"
    
    if ($Confirmation -eq 'yes') {
        Disable-UserAccount -SamAccountName $Username
        Write-Host "`nOffboarding process completed." -ForegroundColor Cyan
    } else {
        Write-Host "Operation cancelled by user." -ForegroundColor Yellow
    }
    
} catch {
    Write-Host "Critical error: $($_.Exception.Message)" -ForegroundColor Red
}