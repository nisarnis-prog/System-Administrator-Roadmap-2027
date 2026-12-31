# Guided practical labs

Prepared by Nisar Muhammad. These procedures are instructional for disposable, isolated virtual machines. The procedures have not been run in a test environment.

## 1. Inventory the workstation and check virtualization

Time: 45 minutes. Requires a Windows workstation you own or are authorized to inspect. No software purchase or administrative changes are required.

1. Open Task Manager → Performance. Record installed memory, logical processors and the reported virtualization state.
2. Open System Information with `msinfo32`. Record BIOS Mode and Secure Boot State. Open `tpm.msc` to check TPM availability.
3. Open Settings → System → About and Activation. Write down edition and activation state separately.
4. Open Disk Management and locate the OS volume. Record file system and available storage without modifying partitions.

Expected result: a baseline suitable for planning a Hyper-V guest. Compare the workstation inventory to the intended host and guest resource budgets. If a firmware feature is unavailable, inspect host compatibility before attempting configuration. Cleanup: close tools. Portfolio: sanitized inventory and one explanation of the difference between host and guest capacity.

## 2. Build the flat private Hyper-V network

Time: 60 minutes. Requires supported Windows host edition, enabled hardware virtualization, sufficient storage and host administrator rights. Guest operating systems need appropriate media and entitlements.

1. Enable Hyper-V through Turn Windows features on or off and restart if prompted.
2. In Hyper-V Manager → Virtual Switch Manager, create a **Private** switch named Private-Lab. Do not use an external or bridged switch for lab DHCP.
3. Create DC01 and CL01 as Generation 2 virtual machines using official Windows Server and Windows 11 media. Confirm installation media architecture and Secure Boot settings. Use a supported virtual TPM configuration for Windows 11. Windows 11 must be a domain-join-capable edition.
4. Attach only the private switch. At VM consoles configure DC01 as 10.77.10.10/24 and CL01 as 10.77.10.50/24. Leave the gateway blank until routing is introduced.
5. On the host run `Get-VMSwitch -Name Private-Lab` and `Get-VMNetworkAdapter -VMName CL01`. In each guest run `ipconfig /all`.

Expected result: isolated guests with the planned addresses. A failed ping can reflect a guest firewall, so check switch binding and select an allowed protocol before treating it as proof of isolation. Cleanup: detach lab guests before removing the dedicated switch. Portfolio: topology and verified binding.

## 3. Promote DC01 to the first domain controller

Time: 90 minutes. Requires a clean Windows Server 2025 guest, approved installation media, fixed lab address and local administrative access. Use evaluation media under its terms or appropriately licensed media.

1. Rename the guest DC01 through Server Manager → Local Server. Restart and verify its private adapter and address.
2. Open Server Manager → Manage → Add Roles and Features. Select role-based installation and Active Directory Domain Services. Include management tools.
3. From the notification flag select Promote this server to a domain controller. Choose Add a new forest. Enter corp.example.test. Preserve DNS and Global Catalog for the first DC.
4. Set a Directory Services Restore Mode password and store it securely. Review the prerequisites, functional level, paths and NetBIOS name before installation. Expect an automatic reboot.
5. Run `Get-ADDomain` and `Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.corp.example.test -Server 10.77.10.10`.

Expected result: the domain is discovered and a locator record points at DC01. If promotion stops, inspect the exact prerequisite error. If client discovery later fails, verify guest DNS and time first. Cleanup for a clean retry: rebuild the isolated first DC from disposable media before adding dependent clients. Portfolio: redact credentials and record the role, address, DNS query and dependency order.

## 4. Establish DNS, DHCP and client discovery

Time: 85 minutes. Requires DC01 and verified private-switch isolation. DHCP authorization requires an appropriate lab account. Do this before adding the routed client subnet.

1. In DNS Manager, add an A record for fs01 in corp.example.test when FS01 is assigned 10.77.10.20. Create the 10.77.10 reverse lookup zone and add the corresponding pointer record.
2. Add the DHCP Server role with management tools, complete post-install configuration and authorize it in the lab directory where required.
3. In DHCP Manager → IPv4 → New Scope, use 10.77.10.100–149 with a 255.255.255.0 mask. Set DNS to 10.77.10.10 and DNS suffix to corp.example.test. Omit a gateway in the flat topology. Activate the scope after checking switch binding again.
4. At the CL01 console set IPv4 address and DNS to automatic. Run `ipconfig /renew`, then inspect `ipconfig /all`.
5. Compare DNS queries for fs01, DHCP Manager's lease entry and the client's active adapter. Validate the forward and reverse queries separately.

Expected result: CL01 leases a pool address and can query DC01. If the client receives a 169.254 address, check scope activation, server authorization, service state and layer-2 binding. Rollback: deactivate this scope and restore the client’s saved static settings. Portfolio: lease, options and DNS output. Assignment: describe where a relay would sit after segmentation.

## 5. Join CL01 and scope one Group Policy Object

Time: 80 minutes. Requires domain-capable Windows 11, correct AD DNS and time, authorized join credentials and a verified local administrator for rollback.

1. Verify the DC locator query from CL01. Open `sysdm.cpl` → Computer Name → Change, enter corp.example.test, and join using the authorized lab identity. Restart.
2. In Active Directory Users and Computers create Workstations and a Pilot OU under it. Move CL01 to Pilot after deciding the correct pilot scope.
3. In Group Policy Management create and link Pilot-Logon-Notice to Pilot. Under Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → Security Options, set the interactive logon message to synthetic lab text.
4. On CL01 run `gpupdate /target:computer`, then run `gpresult /scope computer /r` with appropriate privileges and test sign-in behavior.
5. Confirm one machine outside the pilot would not receive the setting based on its scope or validate it with an additional lab guest.

Expected result: the policy is listed as applied for CL01. If denied, inspect filtering, link status and the GroupPolicy Operational log. Rollback: restore the recorded baseline and verify effective state before unlinking. Use the VM console and working local administrator before any unjoin. Portfolio: policy scope, resulting behavior and rollback evidence.

## 6. Configure and validate a file share

Time: 75 minutes. Requires FS01 joined to the lab, a separate test folder and two synthetic users.

1. Create GG-Finance-Readers and GG-Finance-Editors as global security groups. Put ava.reader and eli.editor into their corresponding role groups.
2. Nest those groups in DL-Finance-Read and DL-Finance-Modify domain local security groups. Assign the domain local groups access at the resource.
3. On FS01 create C:\LabShares\Finance. Inspect inherited access. Grant Read to DL-Finance-Read and Modify to DL-Finance-Modify while preserving system and administrator access.
4. Share the folder as Finance. In the share ACL grant appropriate Read or Change to the planned resource groups. Retest expected effective access under both layers.
5. Sign in separately as both users and test opening, creating and deleting synthetic files via \\fs01.corp.example.test\Finance. Inspect the share ACL with `Get-SmbShareAccess -Name Finance`.

Expected result: ava.reader reads but cannot write. eli.editor can modify under both ACL layers. If a group change has no effect, start a fresh user session and inspect the token. Rollback: remove the test share or restore only the affected access entries. Portfolio: permissions matrix and positive and negative tests.

## 7. Install and diagnose a Linux web service

Time: 70 minutes. Requires a supported Ubuntu Server guest (LX01 at 10.77.10.30), approved package access and an administrative lab account. Keep console access.

1. Verify the guest interface and address with `ip -br addr`. Inspect disks with `lsblk`.
2. If approved egress or an authorized mirror is available, run `sudo apt update` and review `sudo apt install nginx`. Install only on LX01.
3. Run `systemctl status nginx --no-pager`, `ss -ltn` and `curl -I http://127.0.0.1` to check service, listener and local HTTP independently.
4. From CL01 run `Test-NetConnection 10.77.10.30 -Port 80`. If this fails but loopback works, compare listener bindings and the lab firewall record.
5. Inspect `journalctl -u nginx --since today`. Record which observation narrowed the fault.

Expected result: local HTTP works and the approved client can reach the intended listener. Rollback: stop and remove the package only if installed for this lab and review package removal before applying it. Portfolio: exact observations at each boundary, without publishing unrelated logs.

## 8. Test recovery without overwriting current data

Time: 60 minutes. Requires FS01 or an equivalent test share, separate backup storage and a synthetic document.

1. Create a version-one file under the disposable share and calculate `Get-FileHash -Algorithm SHA256` for that file.
2. Copy it to the independent recovery target. Record backup point time and storage location. Make a newer version at the original path.
3. Restore the earlier copy to an alternate directory. Keep the current source in place.
4. Compare the recovered SHA-256 with the original version-one hash. Record elapsed recovery time. Verify intended read permissions under a separate synthetic identity.
5. Compare the measured backup age and recovery duration with your stated RPO and RTO.

Expected result: the recovered data matches version one, the current version remains intact, and a separate user can validate access. If it differs, inspect the version selected and source consistency before repeating. Cleanup: remove only your synthetic copies under the documented retention policy. Portfolio: restore report and explanation of why a successful backup job alone would not prove recovery.


# Additional guided exercises

Prepared by Nisar Muhammad. Expected observations are instructional. These procedures have not been executed as end-to-end labs.

## 9. Confirm the scope of a local Windows account

**Time:** 40 minutes. **Prerequisites:** Disposable CL01, local administrative access, Windows licensing as in the CL01 build.

1. Open Computer Management → Local Users and Groups → Users. Create a synthetic lab.reader. Record group memberships, and keep the account out of Administrators.
2. Create C:\LabData\ReaderTest and a synthetic note. In Advanced Security record its initial inherited access.
3. Set intentional Read & execute access for the test identity where consistent with the lab baseline. Check Effective Access before testing.
4. Sign in separately as lab.reader. Read the note, then attempt an expected denied write. Compare the result with the recorded ACL.

**Result and validation:** The account remains standard and the allowed/denied tests agree with effective rights. If editing works, look for inherited grants before changing the ACL. **Cleanup:** Remove the test access entry and disable the synthetic user. **Assignment and evidence:** Explain two ways a group membership could change effective access, then save the synthetic test matrix.

## 10. Audit a single allowed file read

**Time:** 55 minutes. **Prerequisites:** FS01 configuration complete, synthetic folder, local lab auditing rights.

1. Record the existing Advanced Audit Policy for Object Access → Audit File System.
2. Enable success auditing for the isolated exercise. In the folder's Advanced Security → Auditing, add an entry scoped to the test user and a specific read operation.
3. Perform the synthetic read and inspect Event Viewer → Windows Logs → Security for the relevant object event after that timestamp, such as 4663 when applicable.
4. Compare subject, target object, access and time. A success audit covers the observed operation, not every possible action the user could perform.

**Result and validation:** The matching record reflects the anticipated principal and target. Check both category and object auditing if the record is absent. **Cleanup:** Reapply the saved audit baseline and remove only your object audit entry. **Assignment and evidence:** Explain why enabling auditing everywhere indiscriminately complicates investigation.

## 11. Compare VM disks and host capacity

**Time:** 55 minutes. **Prerequisites:** Hyper-V console, disposable non-DC guest, suitable free host space.

1. Record guest free space and hypervisor volume free space separately.
2. Create a new dynamically expanding VHDX at an explicitly named lab path. Attach it to the disposable guest in VM Settings.
3. Inside the guest, identify the new disk by size and attachment order before initializing it. Only format that new disk, then copy synthetic data onto it.
4. Compare `Get-VHD -Path <exact-lab-vhdx-path>` on the host with `Get-Volume` inside the guest.

**Result and validation:** Guest logical usage and host consumption are recorded separately. If the host is short of space, stop the exercise and inspect storage use. **Cleanup:** Detach the new disk before removing the dedicated artifact. **Assignment and evidence:** Estimate headroom for four guests and capture measurements.

## 12. Import an independent disposable copy

**Time:** 70 minutes. **Prerequisites:** Hyper-V host with independent export storage and a disposable guest. Do not clone a running domain-controller identity for this exercise.

1. Shut down the disposable guest and export it through Hyper-V Manager → Export.
2. Use Import Virtual Machine. Choose the option to copy and create a new unique VM ID.
3. Leave the imported copy disconnected or on an independent private switch. Existing hostnames, IP addresses and other guest identity can persist.
4. Boot the copy by console and inspect a known synthetic file. Verify that its storage is distinct from the original disk chain.

**Result and validation:** A separate copy opens without a dependency on the original disk chain. Check any stale switch mapping at import. **Cleanup:** Power off and retain or retire only the dedicated clone. **Assignment and evidence:** Explain which losses this export survives and which it does not.

## 13. Compare RAID choices without modifying a disk

**Time:** 45 minutes. **Prerequisites:** Offline worksheet, four equal nominal 2 TB drives. No software license required.

1. Compute RAID 0 usable capacity by adding all members. Then calculate RAID 5 and RAID 6 after one and two drives' worth of parity respectively.
2. Compute RAID 10 by pairing mirrors and striping across them. Draw two failure cases: failures in a single pair and failures in two different pairs.
3. Record one workload for each trade-off and a backup destination outside the failure domain.
4. Have another learner recalculate one row and check a loss scenario.

**Result and validation:** Nominal results are 8, 6, 4 and 4 TB respectively, before overhead. **Cleanup:** Offline worksheet only. **Assignment and evidence:** Specify an independent recovery path for a deleted file.

## 14. Plan Azure access and cost before deployment

**Time:** 70 minutes. **Prerequisites:** Offline by default. Actual deployment requires a separately authorized test subscription, permissions and cost approval.

1. Draw a subscription, resource group, virtual network, VM and disk. Keep administration private in the design and define the approved administrative path.
2. Assign a permitted operator identity a specific scope. Describe the intended network security group decisions separately.
3. List billable compute, storage and other dependencies. Write the expected cleanup step for each, even if the VM is deallocated.
4. Review a fictional case where network rules allow access but management-plane RBAC denies an action. Record which evidence differentiates the layers.

**Result and validation:** Each resource has an owner, access scope and teardown step. **Cleanup:** The default exercise creates no resources. **Assignment and evidence:** Include a simulated denial and budget-alert limitations in the design.

## 15. Interpret a synthetic mail trace

**Time:** 60 minutes. **Prerequisites:** Offline mail worksheet. An actual trace requires authorized Exchange Online access and a suitable plan.

1. Create a synthetic message ID, sender, recipient and timestamps. Write an inbound scenario marked “accepted,” followed by either “delivered” or a policy rejection.
2. Map the MX destination and the difference between transport delivery and mailbox access. Annotate sender policy using SPF, DKIM and DMARC.
3. Compare whether a failure occurred before acceptance, at a filtering decision or after delivery. List the independent evidence for each branch.
4. Draft the reply to the requester describing the next correct check and the data still needed.

**Result and validation:** The assigned diagnosis follows the trace events and does not infer delivery from a DNS lookup alone. **Cleanup:** Offline. **Assignment and evidence:** Produce the stipulated trace and clearly label it synthetic.

## 16. Evaluate an offline Conditional Access pilot

**Time:** 70 minutes. **Prerequisites:** No tenant needed. A live exercise would need an authorized disposable tenant and licensing for the controls in scope.

1. Define pilot app, group, authentication control and separate emergency access. Write three sign-in cases beforehand.
2. Model a matching pilot sign-in, a missing required factor and an out-of-scope user. Record whether the policy applies before evaluating grant conditions.
3. Explain what a report-only review would record, and how the responsible administrator would recover from a blocked pilot.
4. Inspect the three rows with a second reviewer. Keep tenant enforcement out of this exercise.

**Result and validation:** Each policy decision can be reproduced from the input conditions. **Cleanup:** Offline. **Assignment and evidence:** Identify which decision changes if the device compliance condition is added, and note the extra dependency.

## 17. Design an Intune deployment acceptance test

**Time:** 65 minutes. **Prerequisites:** Synthetic devices and app package description. Live deployment needs an authorized Intune environment and applicable licenses.

1. Create a group for two disposable test devices. Describe a package with install and uninstall actions and a realistic version detector.
2. Compare a new system with one already at the target version. Decide separately what the installer and detection rule should report in each case.
3. Model a wrong-context detection failure. Record which management extension and application records you would inspect.
4. Define a rollback trigger, uninstall validation and a decision to expand only after the pilot passes.

**Result and validation:** A second learner can infer status from the worksheet and identify why an installation can fail detection. **Cleanup:** No live actions. **Assignment and evidence:** Add an update-ring pilot condition and explain how it differs from app targeting.

## 18. Follow Configuration Manager policy and content

**Time:** 65 minutes. **Prerequisites:** Offline site diagram, simulated client evidence. A live site needs applicable ConfigMgr, SQL Server and WSUS prerequisites.

1. Draw a primary site, management point, distribution point and software update point. Label policy, content and update flows separately.
2. Assign an isolated IP range to a synthetic boundary and map it to a boundary group with a content location.
3. For a case in which policy arrives but content does not, read the synthetic LocationServices and ContentTransferManager observations. Ask whether an installer log should exist yet.
4. Record the single plausible corrective change to the lab design and show what would validate it.

**Result and validation:** The evidence isolates content location or transfer before installer troubleshooting. **Cleanup:** Offline. **Assignment and evidence:** Add a second branch and document appropriate content assignment.

## 19. Verify a segmentation pilot without cutting off management

**Time:** 85 minutes. **Prerequisites:** FW01 console, the flat lab already functioning, saved VM and network settings. Use an authorized virtual router only.

1. Create separate private virtual switches for the pilot clients and servers. Verify no guest is bridged to a physical LAN.
2. Assign documented gateway addresses to FW01. Keep the console attached. Move one disposable client and configure its intended static address, gateway and DC01 DNS.
3. Record explicit permitted directory, DNS and application flows before testing. Consult the vendor's supported AD port guidance rather than guessing a partial rule set.
4. Compare one permitted service flow and one blocked administrative flow from the intended source. Confirm both outcomes in policy logs where available.

**Result and validation:** The intended allowed flow works and the blocked one remains closed. **Cleanup:** Reconnect only the pilot client to the saved flat topology if the pilot fails. **Assignment and evidence:** Document relay prerequisites before introducing DHCP on the new subnet.

## 20. Rehearse the capstone handover

**Time:** 100 minutes. **Prerequisites:** Disposable client, verified local administrator, stable lab and synthetic data only.

1. On the fresh client verify interface settings, DHCP or static address, DNS locator and domain join. Compare policy and role access with the acceptance worksheet.
2. Test the approved Linux service and a prohibited management action from the specified source zones.
3. Run the read-only report and capture only synthetic output. Record any non-terminating or terminating error and how it affects the handover.
4. Restore a synthetic file to an alternate path and record integrity verification. Have a second learner reproduce one test from your documented procedure.

**Result and validation:** Accepted services work for their intended test roles, an expected denial is visible and the independent restore meets the stated test threshold or has a documented gap. **Cleanup:** Remove only the disposable client and synthetic test outputs when retained evidence is complete. **Assignment and evidence:** Publish a sanitized case study and clearly label simulated alternatives.


## 21. Compare Windows editions before selecting media

**Time:** 35 minutes. **Prerequisites:** Offline worksheet and Microsoft's Windows 11 specifications; no license purchase.

1. List domain join, Hyper-V host support and management requirements separately.

2. Read the installed edition in Settings → System → About on an authorized machine.

3. Record the supported build choice for CL01 and explain how installation and activation differ.

**Expected result.** One valid lab edition and its guest entitlement are documented.

**Independent check.** Compare each assumed capability with the official edition comparison.

**Troubleshooting.** A guest edition and host virtualization capability are different dependencies.

**Cleanup.** No system change.

**Assignment.** Compare a licensed build with an evaluation option without bypassing terms.

**Portfolio evidence.** Edition decision matrix and source URL.


## 22. Inspect Windows partition and volume layout

**Time:** 45 minutes. **Prerequisites:** CL01 console and read-only access to Disk Management.

1. Open Disk Management and record the number of disks before selecting any item.

2. Inspect the boot disk's Properties → Volumes and note partition style. Inspect the OS volume's file system separately.

3. Compare with Get-Disk and Get-Volume. Explain what you would back up before modifying the disk.

**Expected result.** The worksheet identifies GPT or MBR independently of the file system.

**Independent check.** Compare the GUI and cmdlet outputs for the same disk.

**Troubleshooting.** A drive letter does not identify a physical disk or partition layout.

**Cleanup.** Close tools without initializing or formatting.

**Assignment.** Draw boot, OS and recovery volumes if shown.

**Portfolio evidence.** Sanitized partition inventory.


## 23. Inspect an application event without restarting services

**Time:** 40 minutes. **Prerequisites:** CL01 and Event Viewer access.

1. Open Event Viewer → Windows Logs → Application. Filter a short known time window.

2. Select a specific provider and ID and record the timestamp and message context.

3. Run Get-WinEvent -LogName Application -MaxEvents 10. Determine whether the same event falls into the last ten results.

**Expected result.** Your evidence connects an event source and time to a hypothesis.

**Independent check.** A second learner can open the event by provider and time.

**Troubleshooting.** A one-off warning without impact is insufficient to diagnose root cause.

**Cleanup.** Read-only.

**Assignment.** Annotate which evidence is missing to establish causality.

**Portfolio evidence.** Redacted event record.


## 24. Calculate two subnet masks and check traffic direction

**Time:** 45 minutes. **Prerequisites:** Offline worksheet; use only lab addresses.

1. Write the binary /26 and /27 mask octets and calculate block size.

2. Place .62, .63, .64 and .65 in the appropriate /26 boundaries. Distinguish network and broadcast addresses from hosts.

3. Compare whether .65/26 can treat .62 as local, and predict the role of FW01 if present.

**Expected result.** Both masks and first-hop decisions are reproducible.

**Independent check.** Recalculate one range by bitwise AND and by block-size method.

**Troubleshooting.** Assigning the same mask does not place all hosts in the same subnet.

**Cleanup.** Offline.

**Assignment.** Repeat using .95 and .96 in /27.

**Portfolio evidence.** Worked values and next-hop checks.


## 25. Read an IPv6 configuration

**Time:** 45 minutes. **Prerequisites:** CL01, PowerShell, authorized guest adapter enumeration.

1. Run Get-NetIPAddress -AddressFamily IPv6 and locate link-local addresses on the intended interface.

2. Inspect Get-NetRoute -AddressFamily IPv6 and compare link-local routes and any default route.

3. Use offline documentation addresses 2001:db8:77:10::10/64 and ::20/64 to explain prefix and host portion. Do not assign documentation addresses to a public network.

**Expected result.** The learner distinguishes a link-local address from a routable-design example and sees why interface context matters.

**Independent check.** Compare prefix lengths with routes accepted on the interface.

**Troubleshooting.** Address presence does not imply IPv6 Internet reachability.

**Cleanup.** Read-only.

**Assignment.** Draw a simplified Neighbor Discovery flow.

**Portfolio evidence.** Interface and scope record without personal identifiers.


## 26. Observe IPv4 neighbor discovery safely

**Time:** 45 minutes. **Prerequisites:** Two authorized Private-Lab guests with configured addresses.

1. Run Get-NetNeighbor -AddressFamily IPv4 on CL01 and record relevant initial entries.

2. Perform one approved connectivity test to DC01 after verifying the address.

3. Read the neighbor table again. Compare the resulting address and state with guest virtual NIC information.

**Expected result.** A local neighbor has an IP-to-link-layer mapping or an inconclusive state if it could not be reached.

**Independent check.** Compare the neighbor entry and the Hyper-V adapter MAC for the expected guest.

**Troubleshooting.** A ping firewall denial does not necessarily mean ARP failed.

**Cleanup.** No configuration changes.

**Assignment.** Explain why a routed destination usually resolves via a next hop instead.

**Portfolio evidence.** Sanitized neighbor comparison.


## 27. Locate a role without changing the server

**Time:** 40 minutes. **Prerequisites:** DC01 Server Manager or Windows Server PowerShell access.

1. Run Get-WindowsFeature and locate AD-Domain-Services, DNS and DHCP Server.

2. Compare installed and available roles in Server Manager. Record which role supplies each directory or network function in the lab.

3. Outline how a Core guest would be managed remotely from authorized RSAT without performing the connection.

**Expected result.** A role inventory explains what is installed and how it is administered.

**Independent check.** Compare one feature state with its service or console evidence.

**Troubleshooting.** Seeing a role available does not mean its service is installed or healthy.

**Cleanup.** Read-only.

**Assignment.** Add FS01 and the expected role state to your server inventory.

**Portfolio evidence.** Server role matrix.


## 28. Inspect computer policy scope without enforcing a new GPO

**Time:** 45 minutes. **Prerequisites:** CL01 joined, extant pilot GPO, appropriate access.

1. Run gpresult /scope computer /r and find the applied or denied output.

2. In Group Policy Management compare actual link, OU placement and security filtering.

3. Review the GroupPolicy Operational log at the latest policy refresh. Correlate applied or denied state with one concrete cause.

**Expected result.** The diagnosis refers to the actual effective policy rather than link presence alone.

**Independent check.** Confirm the CL01 object and the resultant policy name independently.

**Troubleshooting.** User and computer scopes are different. Read the correct section.

**Cleanup.** Read-only.

**Assignment.** Predict what would change if CL01 moved out of Pilot.

**Portfolio evidence.** Scope and evidence worksheet.


## 29. Map active directory operations roles

**Time:** 45 minutes. **Prerequisites:** DC01 and authorized directory read access; ActiveDirectory module.

1. Run Get-ADForest and select SchemaMaster and DomainNamingMaster.

2. Run Get-ADDomain and select PDCEmulator, RIDMaster and InfrastructureMaster.

3. List DCs with Get-ADDomainController -Filter *. Inspect Sites and Services, and draw where an optional DC02 would be placed.

**Expected result.** The five roles map to a host and the one-DC topology has no peer to replicate to.

**Independent check.** Compare each reported host with the controller list.

**Troubleshooting.** Do not infer replication failure solely from the absence of a second DC.

**Cleanup.** Read-only.

**Assignment.** Identify how you would check health after adding a peer.

**Portfolio evidence.** Role and optional site topology.


## 30. Review a lab account-lockout timeline

**Time:** 45 minutes. **Prerequisites:** Offline samples or authorized lab Security log access; no forced production lockouts.

1. Start with a synthetic user's reported lockout time. Identify the lab controller and confirm time context.

2. Inspect a provided 4740 sample or actual authorized lab event if present. Record caller computer and time when available.

3. Correlate with the user's session history and an old scheduled credential scenario. Explain why repeated unlocks do not address the source.

**Expected result.** A timeline identifies the evidence needed to distinguish stale credentials from an unknown source.

**Independent check.** Ask a peer which observation would falsify the hypothesis.

**Troubleshooting.** A caller field may be absent or incomplete. Avoid claiming a source without corroboration.

**Cleanup.** Read-only.

**Assignment.** Write a privacy-conscious escalation note.

**Portfolio evidence.** Timeline with source confidence labels.


## 31. Plan LAPS retrieval and validate permissions offline

**Time:** 55 minutes. **Prerequisites:** Read official Windows LAPS documentation; no real recovery password required.

1. Identify intended backup directory, capable device and policy scope. List who may read a managed password and who may manage policy.

2. Mark a pilot OU and separate test device. Draft key acceptance tests for authorized recovery and denial of access to an ordinary user.

3. Write a recovery request and logging plan that never records secret values in evidence.

**Expected result.** A least-privilege retrieval path and separation of duties are documented.

**Independent check.** Check the proposed permissions against the official deployment model.

**Troubleshooting.** Do not apply unmanaged broad read access or publish actual credentials.

**Cleanup.** Offline.

**Assignment.** Describe the transition between two approved administrators.

**Portfolio evidence.** Permission and audit design.


## 32. Verify share visibility separately from authorization

**Time:** 55 minutes. **Prerequisites:** FS01 dedicated test share and two synthetic roles.

1. Open Server Manager → File and Storage Services → Shares and inspect the test share properties.

2. Compare share enumeration and direct access from both roles. Enable access-based enumeration only on the dedicated share after recording its baseline.

3. Repeat both checks and inspect the share and NTFS rights separately.

**Expected result.** Visibility can change without modifying underlying access rights.

**Independent check.** Use the direct UNC path as an independent test of authorization.

**Troubleshooting.** Cached Explorer views can mislead. Verify from a new session as the synthetic user.

**Cleanup.** Restore the test share's original setting.

**Assignment.** Explain why hiding a path is not a substitute for an ACL.

**Portfolio evidence.** Visibility and direct-access table.


## 33. Compare quota reporting and backup retention

**Time:** 45 minutes. **Prerequisites:** FS01 offline design; FSRM role optional only in disposable lab.

1. Choose a synthetic department with a growth assumption. Write hard and soft quota examples and identify the expected notification or enforcement difference.

2. Find the File Server Resource Manager quotas view on an eligible lab host, or sketch the console workflow offline.

3. Decide which requirement is operational capacity and which is retention of recoverable versions.

**Expected result.** Quota choices and backup retention serve separate purposes.

**Independent check.** Assess whether a soft quota will prevent a test user from exceeding the threshold.

**Troubleshooting.** Do not enforce an unreviewed quota on a live or shared directory.

**Cleanup.** Offline unless separately authorized isolated configuration is used.

**Assignment.** Define an alert and a rollback owner.

**Portfolio evidence.** Quota proposal with expected tests.


## 34. Validate a patch plan for Server 2025

**Time:** 55 minutes. **Prerequisites:** Offline test case, Server 2025 lifecycle documentation.

1. List two pilot roles and their uptime constraints. Define maintenance window, dependencies and a validation test for each.

2. Compare a legacy WSUS workflow with a cloud or managed update plan. Record Server 2025 WSUS lifecycle rather than assuming deprecation equals removal.

3. Simulate a bad update with a predefined stop trigger and recovery owner.

**Expected result.** A patch decision has evidence, timing and a defined rollback trigger.

**Independent check.** Confirm the actor, affected server, and before/after service check are named.

**Troubleshooting.** An installed update record alone does not prove the service is healthy.

**Cleanup.** Offline.

**Assignment.** Record one format for a status update after the window.

**Portfolio evidence.** Patch runbook and recovery trigger.


## 35. Separate print and web service dependencies

**Time:** 40 minutes. **Prerequisites:** Offline FS01 roles worksheet; no service installation required.

1. Sketch a Windows print queue flow from client to spooler to device. Sketch IIS from client HTTP request to a site binding and application identity.

2. List likely evidence for each failure: queue or PrintService log versus listener, binding and web server log.

3. Choose one harmless validation request for each role.

**Expected result.** The learner can identify the failing layer from service-specific evidence.

**Independent check.** Compare a working TCP service test with a completed test print or HTTP response.

**Troubleshooting.** A host being reachable says little about queue processing or website authentication.

**Cleanup.** Offline.

**Assignment.** Write two unrelated incident symptoms and the first evidence to ask for.

**Portfolio evidence.** Role-specific validation table.


## 36. Schedule a synthetic Linux heartbeat safely

**Time:** 45 minutes. **Prerequisites:** Disposable LX01 and dedicated unprivileged lab account.

1. Run command -v date to locate the executable. Create a dedicated writable lab log location under the account's home directory.

2. Use crontab -l to record the current entries. In crontab -e add one temporary job using absolute command and output paths and a one-minute schedule.

3. Observe two timestamps, then verify the file owner and use the date strings to confirm frequency.

**Expected result.** The job writes only the intended synthetic log under the lab account.

**Independent check.** Compare scheduled behavior with an interactive test using explicit paths.

**Troubleshooting.** Relative paths and a reduced scheduler environment can change results.

**Cleanup.** Remove only the specific lab line and its file after verification.

**Assignment.** Propose a safer frequency and retention rule for long-term reporting.

**Portfolio evidence.** Two timestamps and verified cleanup.


## 37. Review a Linux guest firewall without blocking it

**Time:** 45 minutes. **Prerequisites:** LX01 console and authorized read access; existing test service.

1. Record intended source networks and port for the test service.

2. Run ss -ltn and sudo ufw status verbose if UFW is installed. Compare the service's listening address and firewall status.

3. Use one authorized client TCP check. If the firewall is inactive or unmanaged, record facts and sketch a scoped rule without enabling it.

**Expected result.** Listener, firewall and remote result are separate observations.

**Independent check.** Verify from both LX01 and its approved client.

**Troubleshooting.** Do not turn on a firewall remotely without a recovery path or clear rules.

**Cleanup.** Read-only policy inspection.

**Assignment.** Draft narrow client and admin rules for the Week 19 topology.

**Portfolio evidence.** Listener and policy baseline.


## 38. Inspect block devices and mount state before changes

**Time:** 45 minutes. **Prerequisites:** LX01 console; no attached disk changes.

1. Run lsblk -f and identify the root disk and file system.

2. Run findmnt and compare source, mountpoint and options. Run df -h and df -i to distinguish storage blocks from inodes.

3. Trace a synthetic proposed home-directory disk expansion to the affected device, filesystem and mount.

**Expected result.** The root volume, filesystem and mount state are described accurately.

**Independent check.** Cross-check a mount with its device and capacity in a second tool.

**Troubleshooting.** Do not format or mount a device merely because its name matches another guest's notes.

**Cleanup.** Read-only.

**Assignment.** Draw a future scratch volume plan without editing fstab.

**Portfolio evidence.** Storage mapping and identifying checks.


## 39. Inspect VM resources and a checkpoint decision

**Time:** 50 minutes. **Prerequisites:** A disposable non-DC guest in Hyper-V; no production host.

1. Compare initial, minimum and maximum memory settings where dynamic memory is supported. Record current host capacity and VM need.

2. Read current checkpoint type in VM Settings. List where virtual disk and checkpoints live.

3. Write recovery decisions for a failed guest update versus complete host loss. Decide which case requires an independent backup.

**Expected result.** The learner records an appropriate use and limitation for each mechanism.

**Independent check.** Verify if recovery artifacts are dependent on the host volume.

**Troubleshooting.** A same-volume checkpoint may be lost with the source volume.

**Cleanup.** No checkpoint is necessary for the written exercise.

**Assignment.** Set a cleanup owner and deadline for any future short-lived test checkpoint.

**Portfolio evidence.** Resource worksheet and recovery decision.


## 40. Plan iSCSI and NAS for different consumers

**Time:** 55 minutes. **Prerequisites:** Offline design, official storage documentation.

1. Draw a file client connecting via SMB to a NAS. Then draw an iSCSI initiator connecting to a storage target presenting a block device.

2. Identify which side provides the file system in each case. Indicate which credentials, zoning or segmentation and backup policy are required conceptually.

3. List one reason to avoid presenting the same uncoordinated writable block volume to multiple hosts.

**Expected result.** Diagrams identify the client, provider and filesystem owner correctly.

**Independent check.** Review who mounts or formats a device and what is exported to clients.

**Troubleshooting.** A storage target exposing blocks and an SMB share are different security and concurrency models.

**Cleanup.** Offline.

**Assignment.** Add an enterprise Fibre Channel alternative and note what replaces IP transport.

**Portfolio evidence.** Two paths and ownership matrix.


## 41. Trace a cloud identity permission request

**Time:** 50 minutes. **Prerequisites:** Offline identity diagrams; tenant optional but not used.

1. Map a fictional application registration to a service principal and user assignment in the same tenant.

2. Separate the identity that signs in, the role that manages the app and the data permission the app requests.

3. Use a sample denial to determine whether the actor cannot sign in or the app cannot perform its operation.

**Expected result.** The learner distinguishes authentication, administrative role and app data permission.

**Independent check.** Verify the chosen least-privilege permission and tenant consent path in official guidance.

**Troubleshooting.** An application role or grant can be excessive even when sign-in succeeds.

**Cleanup.** Offline.

**Assignment.** Compare delegated and application access in one paragraph.

**Portfolio evidence.** Identity and permission diagram.


## 42. Evaluate a synthetic Entra device enrollment record

**Time:** 50 minutes. **Prerequisites:** Offline examples, or authorized output from disposable CL01.

1. Compare known fields from a sanitized dsregcmd /status example with desired Entra registered, joined or hybrid joined state.

2. Add the device management record and compliance result on independent rows.

3. Choose one missing field or mismatch and state which source can verify ownership or enrollment next.

**Expected result.** Identity join, enrollment and compliance states have separate evidence.

**Independent check.** Read a second case with correct join but missing management and explain the next check.

**Troubleshooting.** License, enrollment scope and device restriction issues can exist with successful join.

**Cleanup.** Read-only or offline.

**Assignment.** Draft one safe support response that asks for the missing evidence.

**Portfolio evidence.** Device decision matrix.


## 43. Trace a mailbox access request

**Time:** 45 minutes. **Prerequisites:** Offline Exchange Online role worksheet; no tenant changes.

1. For a fictional team, decide between shared mailbox, distribution group and Microsoft 365 group.

2. Describe Send As and mailbox access as distinct requests. Check service plan and shared mailbox conditions using official provider guidance.

3. Construct one denial case and distinguish mail delivery from opening the resource or sending on behalf of it.

**Expected result.** The request names a collaboration type, role and specific rights.

**Independent check.** Use synthetic delivery and delegation evidence to confirm the plan.

**Troubleshooting.** A distribution list does not store a shared mailbox history.

**Cleanup.** Offline.

**Assignment.** Write the approved request with owner and review date.

**Portfolio evidence.** Recipient and delegation matrix.


## 44. Plan an Intune Windows LAPS and BitLocker pilot

**Time:** 60 minutes. **Prerequisites:** Offline, product documentation; do not display keys or passwords.

1. List supported device join and policy prerequisites for each control. Identify separately which role can request key or password retrieval.

2. Create pilot success and denial cases that verify recovery service availability without copying secrets.

3. Define the escalation path when escrow is pending or access is denied.

4. Document how enrollment, configuration success and compliance results differ.

**Expected result.** The recovery workflow can be rehearsed without exposing credentials.

**Independent check.** Check one authorized case and one standard-user denial on paper.

**Troubleshooting.** An encrypted device or a policy assignment alone does not prove successful recovery escrow.

**Cleanup.** Offline.

**Assignment.** Draft a scope-limited change request and verification step.

**Portfolio evidence.** Policy, actor and recovery matrix.


## 45. Model a Configuration Manager operating system pilot

**Time:** 60 minutes. **Prerequisites:** Offline ConfigMgr architecture, licensed isolated implementation only if separately reviewed.

1. Draw PXE request, distribution point, allowed client collection and deployment task sequence.

2. Identify boot image, network boundaries, target disk risk and the approval required before any action changes a disk.

3. Review a synthetic boot failure and decide whether it occurs before policy, during content download or during image application.

**Expected result.** The worksheet separates provisioning phases and identifies destructive operations.

**Independent check.** Explain how approved hardware identification and collection scope would prevent imaging the wrong device.

**Troubleshooting.** Do not enable a broad, unwanted deployment or real PXE listener for this exercise.

**Cleanup.** Offline.

**Assignment.** Compare manual provisioning with supported task sequence oversight.

**Portfolio evidence.** Provisioning flow and written prevention controls.


## 46. Design firewall rule validation for a VPN user

**Time:** 60 minutes. **Prerequisites:** Offline topology with synthetic remote identity and application subnet.

1. List specific DNS, routing, authentication and destination dependencies before writing any rule.

2. Create one approved service flow and one blocked admin flow from the simulated source.

3. Write both a client-side validation and an edge log observation. Record the policy owner and an expiry for temporary exceptions.

**Expected result.** Tunnel establishment and actual service authorization are evaluated separately.

**Independent check.** Explain what different results imply: successful auth with failed route, or open port with denied app login.

**Troubleshooting.** Avoid broad allow-to-any scope when diagnosing one destination.

**Cleanup.** Offline.

**Assignment.** Add a site-to-site design comparison and identify route ownership.

**Portfolio evidence.** Flow matrix and expected test results.


## 47. Plan a Veeam restore test alongside an offline alternative

**Time:** 60 minutes. **Prerequisites:** Official Veeam documentation; licensed product not required for the planning exercise.

1. Describe the virtualization platform, repository and independent copy. Select file-level and full-VM test cases with distinct acceptance conditions.

2. For a full VM restore, pick an alternate name and a private disconnected target to avoid collision.

3. Use a file copy and hash comparison as the basic lab alternative, and state what it cannot validate about a full VM recovery.

**Expected result.** The plan states backup point, repository independence, VM isolation and measurable acceptance.

**Independent check.** Review the source-to-target dependency and compare measured versus required restoration time.

**Troubleshooting.** A reported healthy job is not equivalent to a completed restore test.

**Cleanup.** No commercial product or live infrastructure is changed.

**Assignment.** Add a simulated repository-capacity failure and escalation owner.

**Portfolio evidence.** Restore plan and limits.


## 48. Prepare a safe read-only task schedule

**Time:** 50 minutes. **Prerequisites:** CL01, inventory example file and disposable working folder; task design only.

1. Run the authorized read-only inventory interactively. Check its projection and distinguish standard output from warnings.

2. Design a scheduled action with explicit script path, working directory and appropriate low-privilege identity.

3. Compare a hypothetical missing module, wrong working directory and denied folder as three distinct failure cases.

**Expected result.** The scheduled context and output destination are reproducible without using broad privileges.

**Independent check.** Review what the account needs to read or write and how it would report failure.

**Troubleshooting.** Do not store credentials in scripts or logs.

**Cleanup.** No scheduled task registration is needed in this exercise.

**Assignment.** Write the validation step you would perform as the scheduled identity.

**Portfolio evidence.** Action plan and error matrix.


## 49. Write an incident and related change from the same case

**Time:** 55 minutes. **Prerequisites:** Synthetic file service ticket and related V2 worksheets.

1. Use the incident template for the first report, timeline and restoration evidence. Label unresolved hypotheses.

2. Write a linked change proposal that addresses the confirmed cause after service restoration. Define scope, impact and rollback separately.

3. Check that the service owner can decide whether the proposed change is acceptable and reproduce the validation.

**Expected result.** Incident and change are linked but have different completion criteria.

**Independent check.** Have a peer find request time, owner, tested fix and rollback trigger.

**Troubleshooting.** Do not present an assumed root cause as observed fact.

**Cleanup.** Offline documentation.

**Assignment.** Create a problem record if the cause remains unresolved.

**Portfolio evidence.** Sanitized incident, change and decision.


## 50. Prepare a timed junior administrator practical interview

**Time:** 70 minutes. **Prerequisites:** Disposable lab or clearly labeled simulated inputs; no hiring promises.

1. Ask a reviewer to select one DNS case, one permissions or service case and one recovery case from the workbook.

2. Start by writing impact and evidence. Run only authorized checks or interpret the mock output. Explain the next decision before changing the lab.

3. Validate the restored service from the test user's perspective and record rollback.

**Expected result.** The answer emphasizes scope, causality and corroboration rather than reciting tools.

**Independent check.** Evaluate safety, diagnosis, recovery and communication using the six-month rubric.

**Troubleshooting.** If the environment is incomplete, describe what can be verified and avoid inventing results.

**Cleanup.** Remove only exercise test artifacts.

**Assignment.** Write one truthful CV bullet with the observed result.

**Portfolio evidence.** Timed evaluation and supporting evidence.
