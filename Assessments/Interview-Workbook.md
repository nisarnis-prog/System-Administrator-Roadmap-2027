# Technical interview workbook

Prepared by Nisar Muhammad

## Windows and networking

### 01. Why does a computer with high RAM usage sometimes work normally?

**Foundation.** Operating systems use available memory for caches. Look at sustained paging, available memory and workload impact together before concluding that RAM is a bottleneck.

### 02. When would you choose an SSD over a hard disk in a lab host?

**Foundation.** VMs issue many small reads and writes. An SSD generally offers lower latency for those workloads. A larger HDD may still suit a separate backup target if recovery-time goals permit.

### 03. How do UEFI, Secure Boot and TPM relate?

**Foundation.** UEFI provides firmware boot services. Secure Boot verifies trusted early boot components. A TPM stores or protects security material. Checking one does not verify the other two.

### 04. How do a partition and a file system differ?

**Foundation.** A partition defines a region on disk. A file system structures files and metadata within a volume. Changing the partition can remove access to a file system, so inspect the exact target first.

### 05. How does an administrator distinguish a process from a service?

**Foundation.** A process is an executing instance of a program. A service is managed by a service controller and may have dependencies and a configured service account. Use both process and service views during diagnosis.

### 06. When does a host use the default gateway?

**Foundation.** It uses the default route when there is no more specific route that matches the destination. A same-subnet target is normally reached on the local link by resolving the relevant link-layer address.

### 07. Why are DNS and DHCP separate services?

**Foundation.** DNS answers name and record queries. DHCP supplies leased client configuration, which can include the address of a DNS resolver. Incorrect DHCP options can break DNS even if the DNS server is healthy.

### 08. Why separate a VLAN from an IP subnet conceptually?

**Foundation.** The VLAN controls a Layer 2 broadcast domain. IP subnetting is a Layer 3 addressing decision. They are often mapped one to one, yet neither alone enforces cross-network policy.

### 09. What does TCP provide that UDP does not?

**Foundation.** TCP provides an ordered reliable byte stream with connection state. UDP transports datagrams with lower protocol overhead and leaves delivery guarantees to the application where needed.

### 10. Why is a public DNS answer insufficient to verify a private domain join?

**Foundation.** The client needs its private directory service locator records. Verify the private resolver and SRV response, then test time and network reachability.

### 11. What is the first usable address of 10.77.10.64/26?

**Applied.** The /26 block spans .64–.127. .64 is the network address and .127 is broadcast in a conventional IPv4 subnet, so .65 is the first usable host address.

### 12. What does a 169.254 address suggest?

**Applied.** The host has assigned an IPv4 link-local address, often after failing to obtain a DHCP lease. Verify the link, VLAN or private switch, then the DHCP service and scope before forcing a static address.

### 13. What does ping prove when it succeeds?

**Applied.** It shows that ICMP echo traffic completed a round trip under current conditions. It does not prove an application is listening or permissions allow the user's operation.

### 14. How do you diagnose an IP that works when the name fails?

**Applied.** Record the configured resolver and query the name normally and directly against the expected DNS service. Compare the answers or error types, then retest the actual protocol by name.

### 15. What should a wireless troubleshooting note include?

**Applied.** Record association, signal, address and DNS as independent observations. A device can associate successfully but fail authentication, DHCP or the application path.

### 16. What would you verify before turning on a lab DHCP server?

**Applied.** Verify every participating guest NIC belongs to the isolated private switch, with no bridge onto the physical LAN. Then activate the lab scope and confirm lease options on a disposable client.

### 17. How do you test for a wrong subnet mask without relying on ping?

**Applied.** Compare the prefix on the active NIC and calculate whether each host expects the other to be local. Compare the route table and chosen next hop. Then use an approved protocol test in each direction.

## Windows Server and AD

### 18. Why should a domain client use the AD DNS service?

**Foundation.** AD DS locator records identify directory services. A public resolver generally cannot find the private locator records for corp.example.test, even if it can resolve external names.

### 19. When does Server Core fit an administration workflow?

**Foundation.** It suits roles whose supported remote or command-line tools cover operational needs. Verify features, recovery access and skills before choosing it because it does not include the full Desktop Experience interface.

### 20. Why are OUs and security groups separate?

**Foundation.** OUs organize objects for management, policy and delegation. Security groups represent authorization principals. Moving a user between OUs does not automatically grant file access.

### 21. What is the purpose of Flexible Single Master Operations roles?

**Foundation.** They coordinate directory operations that require a particular role holder. Identify the role and actual dependency before assuming a transfer is needed.

### 22. How does access-based enumeration improve a share?

**Foundation.** It can hide items the user cannot access when browsing. It does not grant or enforce underlying rights by itself, so permissions remain the security mechanism.

### 23. Does WSUS deprecation mean it is unavailable on Windows Server 2025?

**Foundation.** No. Microsoft distinguishes the end of new feature development from support and servicing on existing releases. Check the version-specific lifecycle before planning a replacement.

### 24. Explain AGDLP for a file share.

**Applied.** Place accounts in global groups for their roles, nest those into domain local groups for the resource, then grant permissions to the domain local groups. This allows role changes without editing each ACL.

### 25. How do you troubleshoot a GPO that is absent from the client report?

**Applied.** Check the computer or user's actual OU, enabled links, policy side, filtering, inherited settings and AD/DNS connectivity. Review resultant policy and its operational logs before editing the GPO.

### 26. Why can an editor be denied by a share with Modify on NTFS?

**Applied.** SMB share permissions and NTFS permissions both apply to network access. A restrictive share ACL can prevent the write even if the file system would grant it locally.

### 27. How do you validate a new reader group without using an administrator?

**Applied.** Sign in as a synthetic account in the reader role, check the current token and exercise open and denied-write cases over the actual UNC path. Administrative access can hide the test fault.

### 28. Why inspect both the audit policy and an object's audit entry?

**Applied.** The policy enables an event category. The object's audit entry chooses principals and actions to record. Both must match the tested activity for useful file audit evidence.

### 29. What would you check before adding a second domain controller?

**Applied.** Check DNS, time, network paths, replication health and site/subnet placement. Keep a supportable backup plan and document how clients discover the new DC.

### 30. Why may group membership look correct but effective access still fail?

**Applied.** The logon session may have a token created before the change, or another layer may deny access. Verify a fresh session and test the actual resource.

### 31. What would you do after a lab user's repeated lockout?

**Applied.** Find which system reported the failures and when, then address the stale credential or other confirmed source. Unlocking alone can allow the same event to repeat.

### 32. How can you retire a pilot GPO safely?

**Applied.** Record the previous state and expected rollback, restore the setting when needed, and verify both resultant policy and behavior. Removing a link alone may not revert every setting.

### 33. How do you distinguish a bad trust relationship from an incorrect user password?

**Applied.** Test whether the machine secure channel is healthy, compare another known test user and review DC and client events. Document scope before resetting any machine or user account.

## Linux and virtualization

### 34. Why does a directory need execute permission?

**Foundation.** Execute on a directory permits traversal or lookup of entries under applicable permissions. A readable file can remain inaccessible when an ancestor directory cannot be traversed.

### 35. How do apt update and package upgrade differ?

**Foundation.** apt update refreshes the repository metadata. Upgrading changes installed packages. Review affected packages and service impact before performing a real change.

### 36. What is different about a Hyper-V private switch?

**Foundation.** It connects attached VMs to each other. An internal switch also connects the host, and an external switch can attach to the physical network. This matters for isolation and DHCP.

### 37. Why does a VM checkpoint not satisfy a host-loss recovery plan?

**Foundation.** A checkpoint can depend on the same host and disk chain as the VM. Recovery from host loss requires a copy that survives that loss and a test using the intended recovery target.

### 38. How do NAS and SAN differ?

**Foundation.** NAS commonly exports files to clients. SAN commonly presents blocks to hosts, which then manage a file system or supported clustered volume. Access management and recovery differ accordingly.

### 39. How do migration and high availability solve different problems?

**Foundation.** Migration moves a workload, for example before maintenance. High availability restarts or shifts service when supported components fail. Neither restores a damaged file version.

### 40. How do you investigate a systemd service after a failed start?

**Applied.** Read service status and relevant journal records, then inspect configuration, service account and dependencies indicated by the error. Validate the listener and a real client action after recovery.

### 41. Why inspect a changed SSH host key before reconnecting?

**Applied.** A changed key can be caused by an authorized reinstall or by connecting to an unintended host. Compare with a trusted console fingerprint before updating the exact known-host entry.

### 42. Why keep a console open while testing new SSH authentication?

**Applied.** A configuration error can block remote access. A retained console or existing working access lets you validate a new independent session and fix problems without lockout.

### 43. How do you distinguish a full Linux volume from exhausted inodes?

**Applied.** Inspect both available blocks and inode use using df -h and df -i. Each regular file needs metadata, so many small files can exhaust inodes without consuming all bytes.

### 44. What causes a dynamically expanding VHDX to fail while the guest has free space?

**Applied.** The host must allocate physical blocks as the file grows. Host-volume capacity can run out before the guest reaches its configured logical disk limit.

### 45. Why keep a cloned VM disconnected at first boot?

**Applied.** A new registration does not guarantee the guest has a different hostname, static IP or directory identity. Isolation lets you inspect and change test identity without conflicts.

### 46. What does a four-disk RAID 5 design provide with 2 TB drives?

**Applied.** Nominal usable space is about 6 TB before overhead and it tolerates a single member failure. It provides redundancy but neither earlier versions nor a separate history.

### 47. Can a four-disk RAID 10 always survive two failed disks?

**Applied.** No. Two failures in one mirror pair can lose that pair. Two failures in different pairs can be survivable. A backup should protect against failures beyond the array layout.

### 48. How would you distinguish high storage latency from insufficient capacity?

**Applied.** Inspect free space, operation latency, queue and workload patterns at both guest and host. Low free space and slow I/O may coexist but are different observations.

### 49. Which check helps distinguish a blocked port from a dead web service?

**Applied.** First check the local listener and loopback request. If they succeed and the approved remote TCP request fails, inspect network path, listen interface and filtering.

## Cloud and identity

### 50. How does Azure IaaS differ from SaaS?

**Foundation.** IaaS gives the customer more operating system and network responsibility. SaaS abstracts the application platform, but the customer still manages identity, tenant configuration and data responsibilities.

### 51. What do an Azure subscription and a resource group organize?

**Foundation.** A subscription is an administrative and billing boundary. A resource group groups resources for ownership and lifecycle operations within a subscription. Permissions can be assigned at these and other scopes.

### 52. What makes an Entra ID user different from an AD DS account?

**Foundation.** Entra ID provides cloud identity with cloud authentication and access policies. AD DS provides domain-based identity and services such as Group Policy. Synchronization can relate accounts without making the platforms identical.

### 53. How do authentication and authorization differ?

**Foundation.** Authentication establishes an identity. Authorization decides whether that identity may perform a particular action. A valid sign-in can still be followed by an access denial.

### 54. Why might a user satisfy MFA but still be denied access?

**Foundation.** A policy can additionally require device compliance, approved application context or another control. Inspect the sign-in record and applicable policy result before changing the authentication method.

### 55. How do Entra joined and hybrid joined devices differ?

**Foundation.** An Entra joined device is joined to Entra ID. A hybrid joined device is also joined to on-premises AD DS and has the supported Entra device identity. Either state must be distinguished from Intune enrollment.

### 56. What is a service principal compared with an app registration?

**Foundation.** An app registration describes an application's identity and settings. A service principal represents the application's identity in a tenant where it can receive permissions and policy.

### 57. Why might PIM help a tenant administrator?

**Foundation.** Privileged Identity Management can grant access just in time under applicable rules. This reduces standing privilege and improves records of role activation, with licensing and operational dependencies.

### 58. How do SPF, DKIM and DMARC work together?

**Foundation.** SPF evaluates sending authorization for an envelope domain. DKIM checks a signed message. DMARC evaluates alignment with the visible From domain and applies the domain owner's policy.

### 59. When is a shared mailbox more appropriate than a distribution group?

**Foundation.** Use a shared mailbox when multiple approved people need a common message history or shared replies. Use distribution for relaying copies to recipients. Verify product licensing and access conditions.

### 60. Why use separate privileged and day-to-day identities?

**Foundation.** It reduces routine exposure to elevated access and clarifies audit records. Administrative identities should use strong authentication and remain scoped to the role.

### 61. Why can a stopped Azure VM still cost money?

**Applied.** Deallocation affects compute billing, but kept disks, addresses or other resources may still incur charges. Inspect the actual resource list and cost records before calling a lab cleaned up.

### 62. Why are Azure roles and NSG rules checked independently?

**Applied.** A role controls what a principal can do through authorized interfaces. A network security group (NSG) controls network flows. Authorization to manage a resource does not establish network reachability.

### 63. Why use report-only mode for a Conditional Access pilot?

**Applied.** It allows review of projected outcomes before enforcement. It helps validate scopes and dependencies, but still requires a tested recovery strategy and suitable licensing before deployment.

### 64. Which distinction matters when planning Conditional Access licenses?

**Applied.** The baseline Conditional Access feature requires an eligible licensing entitlement such as P1. User or sign-in risk policies require capabilities associated with P2. Verify all users and policy dependencies for the scenario.

### 65. What causes a missing synchronized identity?

**Applied.** Typical causes include filtering, source attribute conflict, incorrect scope or sync health. Check the intended source, connector evidence and projected target before editing the cloud object.

### 66. Why can a private AD suffix need a different cloud sign-in suffix?

**Applied.** Cloud sign-in typically uses a domain that the tenant has verified. Keep the private test namespace for AD and model an eligible verified UPN suffix for actual cloud scenarios.

### 67. How do you start investigating an email that never arrived?

**Applied.** Confirm sender, recipient and time. Check message trace and whether it was rejected, deferred or delivered. Correlate with DNS only when tracing indicates routing or authentication.

### 68. Which tasks are reasonable without a Microsoft 365 test tenant?

**Applied.** Map roles, evaluate fictional sign-ins, model mail flow and build a hybrid attribute worksheet. Label the results as simulated and avoid claiming actual tenant validation.

### 69. What does a verified domain prove in Microsoft 365?

**Applied.** It establishes authorized control for the domain verification process. Mail routing and authentication still require appropriate records and testing.

## Endpoint and security

### 70. What is the difference between MDM and MAM?

**Foundation.** Mobile device management configures and tracks enrolled devices. Mobile application management protects selected app data and behaviors. App protection can be relevant even when a device is not fully managed, depending on prerequisites.

### 71. Why validate BitLocker recovery key escrow before expanding policy?

**Foundation.** Encryption can prevent access when hardware or boot state changes. Ensure authorized recovery and control key access before relying on broad deployment. Do not reveal keys in evidence.

### 72. How do Configuration Manager management and distribution points differ?

**Foundation.** The management point supports policy and client communication. A distribution point supplies content. A device can receive policy successfully but fail to locate content.

### 73. Why do Configuration Manager boundaries matter?

**Foundation.** Boundary groups help clients determine where to seek services and content. Incorrect boundary design may steer them to a wrong or unavailable site resource.

### 74. What are the three parts of the CIA triad?

**Foundation.** Confidentiality restricts information access, integrity protects correctness, and availability keeps services reachable when needed. A control can improve one property while introducing operational constraints elsewhere.

### 75. How do antivirus and EDR differ?

**Foundation.** Antivirus detects or blocks certain malicious files and behaviors. Endpoint Detection and Response adds richer event correlation and investigation or response workflows depending on product. Neither replaces patching and least privilege.

### 76. Why does an Intune app fail detection after an installer succeeds?

**Applied.** Deployment success requires that the configured detection finds the expected state. Installer exit status does not prove the version, installation path or user/system context matched the rule.

### 77. How can you safely pilot an update ring?

**Applied.** Use a small eligible group, document restart behavior and compliance measures, establish a rollout and rollback decision, and compare reported state with actual installed updates.

### 78. How would you diagnose a missing Intune device record?

**Applied.** Check join and enrollment state independently. Verify assigned entitlements, enrollment scope, device restrictions and management logs before trying enrollment again.

### 79. Which logs help locate a Configuration Manager deployment failure?

**Applied.** Start with location and content logs when no package appears, then inspect installer activity such as AppEnforce.log for an application whose content arrived. Choose logs based on the failing phase.

### 80. What must be documented for a co-managed device?

**Applied.** Document which workload authority controls each function and how assignments apply. A change in one console can be ineffective when the other service owns that workload.

### 81. What should a change ticket for a firewall rule capture?

**Applied.** Record direction, source, destination, protocol, owner, reason, review date and explicit allowed and denied tests. A named application alone is not sufficient for safe or reproducible policy.

### 82. Why is successful VPN login not proof of file service access?

**Applied.** The tunnel can establish while routing, DNS, firewall rules or the user's file permissions still fail. Test each dependency from the actual remote source.

### 83. How do you prioritize a vulnerability remediation backlog?

**Applied.** Consider affected assets, exposure, severity, exploitability as assessed by authoritative sources, compensating controls and service criticality. Set owners and verify installed or configured remediation.

### 84. What is the difference between preserving evidence and restoring operations?

**Applied.** Restoration aims to recover authorized service. Evidence preservation protects facts needed for incident understanding. Coordinate the two through the incident lead because some recovery actions change evidence.

### 85. Why validate uninstall during an application pilot?

**Applied.** A successful installation alone does not demonstrate reversibility. Test detection after uninstall and identify remaining data or shared components before relying on rollback.

### 86. How would you restore security logging after a collector outage?

**Applied.** Confirm sources retained local events if configured. Restore collector reachability and ingestion, then verify a known event arrives and record the coverage gap.

## Backup and operations

### 87. How do incremental and differential backups differ?

**Foundation.** An incremental generally captures changes from the applicable prior backup, while a differential captures changes since the last full. Review the product's actual restore chain before assuming either can be restored alone.

### 88. Explain 3-2-1-1-0 in operational terms.

**Foundation.** Track three copies on two media types with one offsite. Add an offline or immutable copy and verify recovery with zero known unresolved failures in the checked process.

### 89. How do an incident, problem and change differ?

**Foundation.** An incident addresses disruption, a problem addresses the suspected or confirmed underlying cause, and a change records a controlled modification. Link the records so immediate recovery and longer-term correction can coexist.

### 90. A service has a 24-hour RPO and a four-hour RTO. What do you measure?

**Applied.** Measure age of the recovered point against acceptable loss and elapsed validated recovery against the time target. A fast restore from three days ago meets only the time objective.

### 91. Why test restoration to an alternate path first?

**Applied.** It preserves current data, avoids an unnecessary destructive change and lets you compare version and contents before deciding on replacement or cutover.

### 92. Why might a backup job succeed but a service still be unrecoverable?

**Applied.** It can exclude a dependency, back up inconsistent data or have missing keys or unreachable storage. Validate the actual service recovery and dependencies instead of relying on job status.

### 93. What do you do when a backup repository runs out of space?

**Applied.** Confirm capacity and retention from the backup system. Use the supported workflow for expanding or retiring data so you don't break a required backup chain. Test a restore afterward.

### 94. What makes a useful rollback trigger?

**Applied.** It is an observable threshold such as a failed sign-in or unavailable service after a defined time. It pairs with a named owner and tested steps so teams can act before the maintenance window expires.

### 95. What evidence belongs in a recovery report?

**Applied.** Include selected point, target, elapsed time, consistency and permissions checks, failures and objective comparison. Record evidence without putting confidential data into the report.

### 96. How do you distinguish a threshold alert from a real service issue?

**Applied.** Compare metric behavior with its baseline, service reachability and user evidence over a relevant interval. Validate before tuning because noisy alerts can also conceal meaningful patterns.

### 97. What is the difference between application availability and recoverability?

**Applied.** Availability deals with continued or resumed access. Recoverability restores an acceptable data and service state after a failure. A redundant service can replicate corruption and still need backup.

### 98. How do you design a practical interview restore exercise?

**Applied.** Use a versioned synthetic file, a known earlier hash and an alternate path. Evaluate scope control, recovery time, integrity and how the candidate preserves current data.

## PowerShell and career

### 99. Why filter PowerShell objects before converting them to text?

**Foundation.** Object properties retain types and names. Once output is formatted as display text, filtering and exporting can lose intended structure or select the wrong representation.

### 100. When do you use Get-Command and Get-Help?

**Foundation.** Use Get-Command to discover names, types and sources. Use Get-Help to inspect parameters and examples. Confirm module and platform prerequisites before running unfamiliar commands.

### 101. What makes a runbook reproducible for a new administrator?

**Foundation.** It names the order, prerequisites and access, identifies the exact target, records expected output, and gives a safe test and rollback. A peer should be able to follow it without undocumented context.

### 102. What does Export-Csv -NoClobber protect in the lab?

**Applied.** It prevents an existing output file from being overwritten. It does not prevent writing a new file to an unintended working directory, so use a scoped path.

### 103. Why might a catch block not run after a cmdlet error?

**Applied.** Some cmdlet errors are non-terminating by default. For operations where the caller should handle failure explicitly, use a suitable terminating error behavior such as -ErrorAction Stop.

### 104. Why does a script work in PowerShell but fail as a scheduled task?

**Applied.** The task can use a different identity, working directory, module set or authorization. Compare these contexts and verify output under the scheduled identity.

### 105. How should an introductory Microsoft Graph query request permission?

**Applied.** Use a narrow delegated scope appropriate to the endpoint, such as User.Read for the test user profile, and confirm tenant consent and signed-in identity. Use an offline sample if a suitable tenant is unavailable.

### 106. What information is essential in a public home lab README?

**Applied.** State the scope, fictional architecture, prerequisites, tests, known limitations and which results were actually executed. Exclude real organizational material, credentials and unnecessary identifiers.

### 107. How would you describe lab experience on a junior administrator CV?

**Applied.** State the environment and observable result, such as validating a scoped GPO and restore in an isolated lab. Avoid employment or production claims the exercise did not establish.

### 108. Why avoid exporting every attribute from Get-ADUser?

**Applied.** Collect only fields relevant to the report. Broader output can expose unnecessary directory data, complicate processing and make public evidence unsafe.

### 109. How do you evaluate a candidate's DNS troubleshooting task?

**Applied.** Look for scope and time, active resolver, direct and default queries, transport confirmation, a reasoned repair and an independent validation. The command list alone is insufficient.

### 110. How do you prevent sample output from becoming a false claim of lab execution?

**Applied.** Label expected output and simulated records explicitly. Record actual device, time, command and observation only after executing the procedure in an authorized environment.
