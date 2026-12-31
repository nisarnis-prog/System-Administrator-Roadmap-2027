# Troubleshooting workbook

Prepared by Nisar Muhammad. Scenarios are simulated.

## 01. Windows installation cannot see its disk

**Scope** — New CL01 only

**Ask first** — Which disk was attached and which controller?

**Evidence** — Check VM Settings → SCSI Controller and installer disk list.

**Interpretation** — No disk in both views points to VM configuration. A visible disk in settings narrows the problem to controller or media.

**Safe response** — Attach the intended empty VHDX. Use supported media; never select another disk to continue.

**Validation** — Verify expected size and that only the disposable disk is listed.

**Prevention** — Save the VM hardware checklist.

## 02. Windows 11 installation says requirements are unmet

**Scope** — CL01 Generation 2 VM

**Ask first** — Which requirement is named?

**Evidence** — Review Windows setup message, memory, Secure Boot template and vTPM settings.

**Interpretation** — The installer checks guest hardware, which can differ from the host.

**Safe response** — Correct supported virtual hardware or use a supported host.

**Validation** — Re-run setup and verify guest edition and firmware.

**Prevention** — Record supported configurations before downloading media.

## 03. A user can sign in but cannot install software

**Scope** — One synthetic CL01 user

**Ask first** — Is the action expected to require admin?

**Evidence** — Use whoami /groups and compare with the approved deployment workflow.

**Interpretation** — Standard accounts may lack installation rights even when sign-in works.

**Safe response** — Use an authorized software deployment path, not broader user permissions.

**Validation** — Confirm installation as designed and standard account status.

**Prevention** — Maintain an approved app catalog.

## 04. The Windows guest seems slow

**Scope** — CL01 only during updates

**Ask first** — What changed and when?

**Evidence** — Task Manager and PerfMon CPU, disk and available memory.

**Interpretation** — High guest disk use can coincide with host pressure; one short spike is inconclusive.

**Safe response** — Allow expected maintenance or address measured resource bottleneck in lab.

**Validation** — Compare the same task before and after.

**Prevention** — Baseline normal workload behavior.

## 05. No IPv4 lease is obtained

**Scope** — CL01 on Private-Lab after DHCP deployment

**Ask first** — When did the lease last work?

**Evidence** — ipconfig /all; DHCP scope, server authorization and VM switch membership.

**Interpretation** — 169.254 indicates no usable DHCP lease was obtained.

**Safe response** — Restore the intended private switch or scope state.

**Validation** — Renew and inspect the lease at both ends.

**Prevention** — Document activation and private scope dependencies.

## 06. Client gets an address from the wrong subnet

**Scope** — CL01 after switch changes

**Ask first** — Which NIC received the lease?

**Evidence** — ipconfig /all; Get-VMNetworkAdapter -VMName CL01.

**Interpretation** — A wrong DHCP server or switch binding can explain unexpected lease options.

**Safe response** — Disconnect the misbound NIC and restore the intended private switch.

**Validation** — Verify addresses and server options before reconnecting any service.

**Prevention** — Label virtual switches and audit DHCP placement.

## 07. Two locally configured guests cannot communicate

**Scope** — CL01 and DC01 before routing

**Ask first** — Do their masks and switches match?

**Evidence** — ipconfig /all; Get-VMSwitch; confirm test protocol firewall status.

**Interpretation** — An address mask mismatch can produce asymmetric reachability.

**Safe response** — Restore documented values. Verify switch membership and approved test flow.

**Validation** — Retest from both directions where allowed.

**Prevention** — Validate addressing before installing roles.

## 08. Name fails but a known IP works

**Scope** — CL01 file access

**Ask first** — Which resolver actually answered?

**Evidence** — Resolve-DnsName with and without -Server 10.77.10.10.

**Interpretation** — Direct query success with default failure points to client settings or resolver path.

**Safe response** — Correct the active adapter DNS or DHCP option; avoid public DNS on the domain client.

**Validation** — Resolve the record normally and test SMB.

**Prevention** — Record DNS server as a capstone acceptance test.

## 09. Hostname resolves to the wrong address

**Scope** — CL01 points to obsolete FS01 IP

**Ask first** — Which record and server supplied the answer?

**Evidence** — Resolve-DnsName fs01.corp.example.test; compare DNS Manager and TTL.

**Interpretation** — A wrong authoritative response differs from a stale cached response.

**Safe response** — Update only the synthetic record after checking ownership and expected IP.

**Validation** — Test direct and normal client queries after TTL or approved cache action.

**Prevention** — Include DNS updates in host-address changes.

## 10. Ping works but SMB does not

**Scope** — CL01 to FS01

**Ask first** — Is TCP 445 reachable and is the share name correct?

**Evidence** — Test-NetConnection fs01.corp.example.test -Port 445; Get-SmbShare on FS01.

**Interpretation** — ICMP success does not establish SMB transport or resource access.

**Safe response** — Correct service, approved firewall scope or share name according to evidence.

**Validation** — Open the resource as the intended lab identity.

**Prevention** — Monitor the application protocol separately.

## 11. Domain join can't locate the domain

**Scope** — CL01 on Private-Lab

**Ask first** — Can it resolve the locator record and is edition supported?

**Evidence** — Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.corp.example.test; ipconfig /all.

**Interpretation** — Wrong DNS can cause a failure before credentials are checked.

**Safe response** — Fix client resolver or lab SRV registration according to evidence.

**Validation** — Retry with an approved account and check computer object.

**Prevention** — Add locator lookup to the build checklist.

## 12. Domain sign-in fails after a time change

**Scope** — One CL01 guest

**Ask first** — Is time in sync, or is only the time zone display different?

**Evidence** — w32tm /query /status; System and Security events where authorized.

**Interpretation** — Clock skew can disrupt Kerberos even when port access works.

**Safe response** — Restore the documented lab time source.

**Validation** — Confirm actual time and successful synthetic sign-in.

**Prevention** — Record time dependencies for the DC and guests.

## 13. New GPO does not appear

**Scope** — CL01 pilot only

**Ask first** — Is CL01 in the intended OU?

**Evidence** — gpresult /scope computer /r; GroupPolicy Operational log.

**Interpretation** — A denied policy differs from one never in scope.

**Safe response** — Fix link, OU or filtering only after evidence identifies it.

**Validation** — Rerun resultant policy and observe effective setting.

**Prevention** — Test pilot and nonpilot scope before broad rollout.

## 14. A user is repeatedly locked out

**Scope** — Synthetic lab identity

**Ask first** — When did it start and which host reports it?

**Evidence** — Look for 4740 on the relevant authorized DC and compare timestamps.

**Interpretation** — An old stored credential or repeating service sign-in can cause recurrence.

**Safe response** — Correct the stale synthetic credential source before unlocking.

**Validation** — Confirm failures stop and the user signs in.

**Prevention** — Use dedicated service identities and document resets.

## 15. Reader can open but cannot save

**Scope** — Finance share, ava.reader

**Ask first** — Is write part of the approved role?

**Evidence** — Get-SmbShareAccess -Name Finance and inspect effective NTFS access.

**Interpretation** — The most limiting applicable layer may block the write.

**Safe response** — Preserve read-only access if expected; otherwise use approved role membership.

**Validation** — Retest under a fresh session and verify expected denied cases.

**Prevention** — Publish a role-to-permission matrix.

## 16. New group member remains denied

**Scope** — Finance share, one user after change

**Ask first** — Did the user start a fresh sign-in?

**Evidence** — whoami /groups and group membership on DC01.

**Interpretation** — Directory membership and current access token can differ.

**Safe response** — Refresh the user session and inspect both share and NTFS layers.

**Validation** — Prove effective access under the actual test user.

**Prevention** — Document propagation and token refresh expectations.

## 17. File audit is empty

**Scope** — FS01 synthetic audited folder

**Ask first** — Was the action covered by policy and the audit entry?

**Evidence** — Review Advanced Audit Policy and the object's Auditing tab.

**Interpretation** — The audit category and matching object entry are separate dependencies.

**Safe response** — Enable only the narrowly scoped required lab audit.

**Validation** — Repeat a synthetic event and match subject and path.

**Prevention** — Keep audited actions and retention documented.

## 18. Linux VM gets no intended address

**Scope** — LX01 after reboot

**Ask first** — Did interface name or Netplan change?

**Evidence** — ip -br addr and journalctl -b.

**Interpretation** — Wrong interface mapping may leave the plan unapplied.

**Safe response** — Use the console and restore the known-good network config.

**Validation** — Check address and local path after reboot.

**Prevention** — Record adapter name and matching interface configuration.

## 19. SSH reaches host but rejects the key

**Scope** — LX01, one synthetic admin

**Ask first** — Which user and key did the client use?

**Evidence** — SSH verbose output and journalctl -u ssh.

**Interpretation** — Transport works. Authentication can fail from key selection or file ownership.

**Safe response** — Correct only the intended lab user's public key or its permissions.

**Validation** — Open a second test session before closing console.

**Prevention** — Keep a dedicated lab key inventory; never publish private keys.

## 20. SSH host key changed after a rebuild

**Scope** — CL01 connecting to LX01

**Ask first** — Was a rebuild expected and authorized?

**Evidence** — Compare the host fingerprint on LX01 console with the client warning.

**Interpretation** — A warning can reflect a rebuild or connection to the wrong system.

**Safe response** — Verify identity from trusted console before updating the exact saved fingerprint record.

**Validation** — Reconnect using the verified fingerprint.

**Prevention** — Record expected fingerprint changes in the rebuild log.

## 21. Web process is running but remote users cannot reach it

**Scope** — LX01 HTTP service

**Ask first** — Does loopback respond? Which address is listening?

**Evidence** — curl -I http://127.0.0.1; ss -ltn; remote Test-NetConnection.

**Interpretation** — Loopback success isolates the problem to binding, firewall or network path.

**Safe response** — Correct the intended listen address or narrowly scoped policy.

**Validation** — Verify the approved client and one blocked path.

**Prevention** — Include bind address and port in the build checklist.

## 22. Linux writes fail despite a mounted disk

**Scope** — LX01 synthetic log filesystem

**Ask first** — Is space, inode count or mount state the constraint?

**Evidence** — df -h; df -i; findmnt.

**Interpretation** — Free bytes do not imply available inodes or writable mounts.

**Safe response** — Clean only approved lab artifacts or address the identified mount issue.

**Validation** — Perform one authorized synthetic write.

**Prevention** — Monitor bytes, inodes and device health.

## 23. VM pauses even though guest reports free space

**Scope** — Hyper-V host during guest writes

**Ask first** — How much space remains on the VHDX host volume?

**Evidence** — Host Get-Volume, VM events and virtual disk file growth.

**Interpretation** — Guest free capacity is independent of host physical capacity.

**Safe response** — Recover or add host capacity safely. Don't manipulate active checkpoint files manually.

**Validation** — Resume and verify guest services and host margin.

**Prevention** — Alert on host volume consumption.

## 24. Imported VM conflicts with original

**Scope** — Two copies of a disposable guest

**Ask first** — Were both copies attached to the same switch?

**Evidence** — Compare VM NICs, guest hostname and static IP.

**Interpretation** — A new Hyper-V ID does not rename the guest or change its IP.

**Safe response** — Disconnect the clone and use a separate switch or distinct identity plan.

**Validation** — Verify each copy has independent address and behavior.

**Prevention** — Default imported copies to disconnected NICs.

## 25. Azure VM compute stopped but spending continues

**Scope** — Offline billing case

**Ask first** — Which resources remain allocated?

**Evidence** — Inspect synthetic Cost Analysis by resource and VM power state.

**Interpretation** — Disk or other related charges can persist even when compute is deallocated.

**Safe response** — Review cleanup for specific authorized disposable resources.

**Validation** — Confirm resource listings and later billing data.

**Prevention** — Document resource ownership and teardown steps.

## 26. An Azure VM cannot be managed from an approved source

**Scope** — Offline VNet case

**Ask first** — Which role and network path are expected?

**Evidence** — Review synthetic RBAC, NSG effective rules, route and guest firewall.

**Interpretation** — A network deny and a role deny happen at different layers.

**Safe response** — Correct only the identified policy and avoid broad public management exposure.

**Validation** — Check effective rules and a successful authorized connection.

**Prevention** — Use baseline templates and approved remote admin paths.

## 27. Mail sent to a shared mailbox never arrives

**Scope** — Offline Microsoft 365 case

**Ask first** — Was it rejected, deferred or delivered elsewhere?

**Evidence** — Inspect a synthetic message trace, recipient and delivery event.

**Interpretation** — A mail flow failure differs from a client view or delegated access issue.

**Safe response** — Correct routing, addressing or mailbox access based on trace.

**Validation** — Confirm delivery with a new synthetic message and mailbox view.

**Prevention** — Keep trace ID and service role ownership in support notes.

## 28. DMARC fails for a forwarded message

**Scope** — Offline synthetic mail headers

**Ask first** — Which identifier failed alignment?

**Evidence** — Compare SPF result, DKIM signature and header From domain with DMARC result.

**Interpretation** — Successful SPF or DKIM alone does not guarantee DMARC alignment.

**Safe response** — Review authorized sender design and forwarding behavior without weakening receiving policy.

**Validation** — Verify aligned controls on a controlled new message.

**Prevention** — Test changes with published reporting before enforcement.

## 29. A licensed test user can't sign in to an app

**Scope** — Offline Entra logs

**Ask first** — Does failure occur in auth, policy or assignment?

**Evidence** — Inspect sign-in status, app and Conditional Access result.

**Interpretation** — Valid credentials can still be denied by grant controls or app assignment.

**Safe response** — Correct the pilot policy or assignment only after validating intended eligibility.

**Validation** — Use a fresh authorized attempt and verify policy trace.

**Prevention** — Use a scoped pilot and monitored recovery account.

## 30. Synchronized user is missing in cloud design

**Scope** — Offline hybrid case

**Ask first** — Is the source object in scope and unique?

**Evidence** — Compare synthetic source OU, UPN and sync run state.

**Interpretation** — Missing cloud object can result from filtering or attribute conflict.

**Safe response** — Correct the offline scope or resolve the owned attribute conflict before sync.

**Validation** — Compare projected source and target records.

**Prevention** — Define source ownership and stage-test scope.

## 31. Intune registration completed but device is not managed

**Scope** — Offline Windows test device

**Ask first** — Which enrollment scope and licenses apply?

**Evidence** — Inspect dsregcmd /status and DeviceManagement-Enterprise-Diagnostics-Provider logs from lab evidence.

**Interpretation** — Entra join, enrollment and compliance are separate states.

**Safe response** — Correct intended enrollment assignment or prerequisites.

**Validation** — Check management record and sync status.

**Prevention** — Publish a supported enrollment checklist.

## 32. Intune app reports failure though the app exists

**Scope** — Offline pilot scenario

**Ask first** — Did the installer or detection fail?

**Evidence** — Review synthetic Intune Management Extension logs and installed version.

**Interpretation** — A successful exit with failed detection often indicates version, path or install-context mismatch.

**Safe response** — Correct the pilot detection rule, then redeploy only to approved devices.

**Validation** — Verify app launches and management reports expected state.

**Prevention** — Test clean and already-installed clients.

## 33. ConfigMgr client receives policy but cannot install app

**Scope** — Offline client data

**Ask first** — Does it get content location and transfer?

**Evidence** — Compare LocationServices.log, ContentTransferManager.log and AppEnforce.log.

**Interpretation** — Missing location points upstream of installer execution.

**Safe response** — Confirm boundary group and distribution status, then retest the pilot.

**Validation** — Verify content arrival and application detection.

**Prevention** — Document boundaries, content versions and pilot coverage.

## 34. A device misses update policy

**Scope** — Offline co-managed device

**Ask first** — Who owns the update workload?

**Evidence** — Compare client collection or Intune assignment, workload status and recent scan evidence.

**Interpretation** — Overlapping management expectations often obscure effective policy.

**Safe response** — Correct pilot workload authority or target scope.

**Validation** — Check policy and actual update offer on a disposable device.

**Prevention** — Maintain a workload ownership matrix.

## 35. VPN connects but file service remains unreachable

**Scope** — Offline network exercise

**Ask first** — Is the internal subnet routed and DNS available?

**Evidence** — Review client routes, DNS result and targeted TCP result.

**Interpretation** — Tunnel establishment does not prove route, name resolution or permitted destination access.

**Safe response** — Restore only required routes and approved policy.

**Validation** — Verify UNC access with the intended user.

**Prevention** — Keep VPN access cases in regression tests.

## 36. Backup job completed but recovery cannot find file

**Scope** — FS01 synthetic data

**Ask first** — Which point and scope included the file?

**Evidence** — Inspect backup selection, timestamp and restore catalog.

**Interpretation** — A job can succeed even when a folder was excluded or a version did not exist yet.

**Safe response** — Select verified older point or correct scope for future jobs.

**Validation** — Restore representative file to alternate path and compare.

**Prevention** — Tie protection scope to service inventory.

## 37. Backup target reports insufficient space

**Scope** — BK01 simulated capacity failure

**Ask first** — Which job or retention change increased usage?

**Evidence** — Review repository free space and retention policy rather than deleting files directly.

**Interpretation** — Capacity pressure can break a backup chain or new restore-point creation.

**Safe response** — Expand capacity or adjust retention only via approved product workflow.

**Validation** — Confirm subsequent backup and restore validation.

**Prevention** — Forecast growth and alert before exhaustion.

## 38. Report script returns no directory rows

**Scope** — CL01 with RSAT and lab directory

**Ask first** — Did the query target the intended OU?

**Evidence** — Review command errors and Get-ADOrganizationalUnit with authorized access.

**Interpretation** — Empty output differs from missing module or invalid search base.

**Safe response** — Correct the documented search base or module prerequisites.

**Validation** — Query known synthetic users and validate schema.

**Prevention** — Pin expected prerequisites and test inputs.

## 39. Scheduled report writes to wrong folder

**Scope** — Offline automation test

**Ask first** — What identity and working directory did the task use?

**Evidence** — Review task action, working directory and run history.

**Interpretation** — Interactive relative paths can differ in scheduled execution.

**Safe response** — Use a dedicated absolute lab path and appropriate permissions.

**Validation** — Verify output under the task's own identity.

**Prevention** — Log working context and fail clearly.

## 40. Monitor alerts but users report normal performance

**Scope** — Offline helpdesk exercise

**Ask first** — Which metric, threshold and window triggered?

**Evidence** — Compare time series, service availability and client observations.

**Interpretation** — Transient load or monitoring noise can differ from a sustained problem.

**Safe response** — Validate the alert and tune only after reviewing baseline and owner criteria.

**Validation** — Verify real service errors would still be detected.

**Prevention** — Review thresholds after workload changes.
