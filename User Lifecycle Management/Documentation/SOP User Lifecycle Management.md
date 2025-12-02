Standard Operating Procedure: User Lifecycle Management

Server IT Department



Purpose

This document outlines the standardized process for onboarding and offboarding users in the BDO Zambia Active Directory environment.



Scope

Applies to all permanent, temporary, and contractor staff requiring IT system access.



User Onboarding Process



Prerequisites

1. HR provides completed "New User Request Form" (CSV format)
2. Manager approval obtained
3. Required system access identified



Automated Onboarding Steps

1\. Place CSV file in `\\\\SERVER01\\IT\\NewUsers\\`

2\. Open PowerShell as Administrator

3\. Execute: `.\\New-UserOnboarding.ps1 -CsvPath "C:\\path\\to\\new\_users.csv"`

4\. Review generated report for any failures

5\. Provide temporary credentials to HR/manager



CSV File Format

Required columns:

\- FirstName

\- LastName  

\- Department

\- JobTitle

\- Manager 



Post-Creation Verification

1. User can log in
2. Home drive (H:) accessible
3. Department group membership correct
4. Email distribution groups added



User Offboarding Process



Trigger Events

1. Employee resignation/termination
2. Contract end date reached
3. Role change requiring access modification



Automated Offboarding Steps

1\. Obtain manager approval for offboarding

2\. Execute: `.\\Disable-UserOffboarding.ps1 -Username "jsmith" -ArchiveHomeDirectory`

3\. Confirm account disabled in Active Directory

4\. Verify home directory archived



Access Review

1. Account disabled
2. Group memberships removed
3. Home directory archived
4. Manager notified



Security Considerations

1. Temporary passwords expire in 24 hours
2. All actions logged for audit purposes
3. Monthly review of disabled accounts
4. Quarterly access review process



Troubleshooting



Common Issues:

1. CSV format errors\*\*: Verify column headers and data types
2. Permission denied\*\*: Run PowerShell as Administrator
3. User already exists\*\*: Check for duplicate usernames
4. Home directory creation fails\*\*: Verify share permissions



Contact Information

For support, contact IT Helpdesk at:

\- Email: helpdesk@server.co.zm

\- Phone: Ext. 5555

