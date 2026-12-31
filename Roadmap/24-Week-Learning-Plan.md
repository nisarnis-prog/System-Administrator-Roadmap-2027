# 24-week learning plan

Prepared by Nisar Muhammad

| Week | Objective | Topics | Practice | Outcome | Resource | Done |
|---|---|---|---|---|---|---|
| 1 | Inventory a workstation | Hardware, OS, storage | Compare Windows and Linux system information | A labeled inventory | [Read](https://learn.microsoft.com/en-us/training/paths/windows-server-deployment-configuration-administration/) | ☐ |
| 2 | Work with both operating systems | Files, users, services | Navigate and compare two guests | A command and UI reference | [Read](https://documentation.ubuntu.com/server/) | ☐ |
| 3 | Address a small network | IPv4, subnetting, gateway | Assign two static lab addresses | Connectivity and address plan | [Read](https://learn.microsoft.com/en-us/windows-server/networking/) | ☐ |
| 4 | Diagnose name resolution | DNS, DHCP, TCP/IP | Trace client settings and test a known port | A repeatable network runbook | [Read](https://learn.microsoft.com/en-us/windows-server/networking/) | ☐ |
| 5 | Deploy Windows Server 2025 | Server roles, AD DS | Promote a lab DC and verify DNS | A working test domain | [Read](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/virtual-dc/active-directory-domain-services-overview) | ☐ |
| 6 | Manage domain objects | OUs, groups, users | Join a client and scope a GPO | Verified policy and sign-in | [Read](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/virtual-dc/active-directory-domain-services-overview) | ☐ |
| 7 | Manage file access | NTFS, SMB, groups | Test allowed and denied accounts | An access matrix | [Read](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/virtual-dc/active-directory-domain-services-overview) | ☐ |
| 8 | Administer a Linux VM | Shell, users, packages | Inspect Linux files and service state | A basic Linux runbook | [Read](https://documentation.ubuntu.com/server/) | ☐ |
| 9 | Operate Linux services | SSH, systemd, logs | Verify access through a dedicated admin account | An access and service record | [Read](https://documentation.ubuntu.com/server/) | ☐ |
| 10 | Build a virtual network | Hyper-V, switches, NICs | Deploy a private lab switch and attach guests | An isolated topology | [Read](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/checkpoints) | ☐ |
| 11 | Plan virtual storage | VHDX, RAID, NAS, SAN | Estimate guest disk use and checkpoint growth | A storage budget | [Read](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/checkpoints) | ☐ |
| 12 | Recover a test VM | Checkpoints and backups | Restore an independent backup to a test path | A recovery comparison | [Read](https://www.cisa.gov/stopransomware/ransomware-guide) | ☐ |
| 13 | Map Microsoft 365 roles | Admin center, Exchange Online | Draft a role and mailbox task matrix | A least-privilege plan | [Read](https://learn.microsoft.com/en-us/entra/identity/conditional-access/overview) | ☐ |
| 14 | Design cloud sign-in | Entra ID, MFA, passwordless | Model users and authentication methods | A test identity plan | [Read](https://learn.microsoft.com/en-us/entra/identity/conditional-access/overview) | ☐ |
| 15 | Review Conditional Access | Report-only, hybrid identity | Trace a sample policy decision | A policy table with rollback | [Read](https://learn.microsoft.com/en-us/entra/identity/conditional-access/overview) | ☐ |
| 16 | Plan device management | Intune, Configuration Manager | Compare deployment and licensing needs | A management decision record | [Read](https://learn.microsoft.com/en-us/intune/intune-service/fundamentals/licenses) | ☐ |
| 17 | Pilot an endpoint policy | Enrollment, updates, compliance | Design an app pilot and BitLocker recovery check | A staged deployment plan | [Read](https://learn.microsoft.com/en-us/intune/intune-service/fundamentals/licenses) | ☐ |
| 18 | Segment an office network | VLANs, routing, firewall, VPN | Build an approved traffic matrix | Verified allow and deny cases | [Read](https://www.cisa.gov/cross-sector-cybersecurity-performance-goals) | ☐ |
| 19 | Set recovery targets | RPO, RTO, retention | Map one service to backup objectives | A written recovery plan | [Read](https://www.cisa.gov/stopransomware/ransomware-guide) | ☐ |
| 20 | Prove recoverability | Offline, immutable, restore | Restore a known test file and time it | A recovery evidence record | [Read](https://www.cisa.gov/stopransomware/ransomware-guide) | ☐ |
| 21 | Query Windows systems | PowerShell, services, disks | Capture system information and disk status | A readable baseline report | [Read](https://learn.microsoft.com/en-us/powershell/) | ☐ |
| 22 | Automate inventory | AD, CSV, Graph, scheduling | Export synthetic records and log errors | A repeatable lab script | [Read](https://learn.microsoft.com/en-us/powershell/) | ☐ |
| 23 | Assemble portfolio evidence | Documentation, monitoring | Write a troubleshooting record and README | A sanitized portfolio outline | [Read](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-readmes) | ☐ |
| 24 | Validate the capstone | Identity, network, restoring | Run the acceptance checklist from scratch | A documented lab handover | [Read](https://learn.microsoft.com/en-us/windows-server/) | ☐ |

## Monthly checkpoints

1. Rebuild basic connectivity and explain the DHCP and DNS checks.
2. Join a fresh test client and prove how a GPO and permission were applied.
3. Recreate one lab VM and verify an independent restore.
4. Document one sign-in and one endpoint decision, including licensing assumptions.
5. Repeat a blocked and allowed network flow and verify a restore.
6. Run the capstone tests independently and publish sanitized evidence.