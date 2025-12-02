&nbsp;Project Overview

This project automates the onboarding and offboarding processes for users in a hybrid Active Directory environment. It was designed to enhance security, ensure compliance, and improve operational efficiency for IT departments, specifically tailored for enterprise settings like BDO Zambia.



&nbsp;Features

1. Automated User Onboarding: Creates AD accounts, assigns to groups, creates home directories, and sets permissions via a CSV input file.
2. Secure User Offboarding: Disables accounts, removes group memberships, archives home directories, and logs all actions.
3. Detailed Logging: All actions are logged for audit and compliance purposes.



&nbsp;Technologies Used

1. Scripting: PowerShell
2. Platforms: Microsoft Windows Server, Active Directory
3. Virtualization: VMware (for lab setup)



Setup and Installation

Prerequisites

1. A Windows Server configured as a Domain Controller.
2. Appropriate permissions to run PowerShell scripts and modify Active Directory.



Steps

1\. Clone this repository to your server.

2\. Navigate to the `Scripts` directory.

3\. Review and modify the variables in the scripts to match your environment (e.g., domain name, file paths).



Onboarding

1\. Prepare a CSV file (`new\_users.csv`) with the required user fields.

2\. Run the script in PowerShell:

&nbsp;  ```powershell

&nbsp;  .\\New-UserOnboarding.ps1 -CsvPath "C:\\Path\\To\\new\_users.csv"

