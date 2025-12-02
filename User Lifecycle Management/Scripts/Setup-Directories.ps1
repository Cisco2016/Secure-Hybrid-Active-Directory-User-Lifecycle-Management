$Directories = @(
    "C:\Scripts",
    "C:\HomeDirectories",
    "C:\HomeDirectories\Archived",
    "C:\IT_Processes"
)

foreach ($Dir in $Directories) {
    if (-not (Test-Path $Dir)) {
        New-Item -ItemType Directory -Path $Dir -Force
        Write-Host "Created directory: $Dir" -ForegroundColor Green
    }
}

$Scripts = @("New-UserOnboarding.ps1", "Disable-UserOffboarding.ps1", "new_users.csv")
foreach ($Script in $Scripts) {
    if (Test-Path $Script) {
        Copy-Item $Script "C:\Scripts\" -Force
    }
}

Write-Host "Directory structure setup completed." -ForegroundColor Cyan