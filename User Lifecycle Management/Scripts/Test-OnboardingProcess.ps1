

Write-Host "=== Testing User Onboarding Process ===" -ForegroundColor Cyan

$TestUsers = @"
FirstName,LastName,Department,JobTitle,Manager
Test,User1,IT,Test Engineer,
Test,User2,Finance,Test Accountant,
"@

$TestUsers | Out-File -FilePath "C:\Scripts\test_users.csv" -Encoding UTF8


.\New-UserOnboarding.ps1 -CsvPath "C:\Scripts\test_users.csv"


Write-Host "`n=== Verification Steps ===" -ForegroundColor Yellow
Write-Host "1. Check Active Directory for new users"
Write-Host "2. Verify home directories created"
Write-Host "3. Confirm group memberships"
Write-Host "4. Test user login (after setting permanent password)"


Write-Host "`nRemember to disable test users after verification!" -ForegroundColor Red