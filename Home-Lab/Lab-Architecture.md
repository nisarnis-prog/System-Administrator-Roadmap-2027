# Capstone deployment and acceptance

## The fictional service request

A small fictional office needs to onboard Windows users, share department documents, host an internal Linux status page and prove it can recover a mistaken deletion. The office starts with one private network. After baseline acceptance, the advanced pilot separates user, server, administration and recovery traffic. Optional management services are designed offline unless separately approved and licensed.

A completed portfolio should answer who can sign in, where directory and file dependencies run, what traffic was permitted, how a failure was diagnosed, and what was actually restored. Use records from your own disposable lab or label the material simulated. Do not publish account passwords, screenshots exposing key material, event records from a real employer or real tenant IDs.

## Deployment order and stop conditions

| Phase | Build | Validation before progression | Stop or recover |
|---|---|---|---|
| 1. Host | Verify firmware, memory, disk, authorized media and Hyper-V. Create Private-Lab. | Host reports a private switch. Guest adapters have no physical bridge. Sufficient free host space remains. | Stop if an unintended physical connection is visible. |
| 2. Guests | Create CL01 and DC01. Start with static .50 and .10 addresses. | Guest consoles display intended subnet and no default route. | Recheck guest NIC binding and remove unintended routes. |
| 3. Directory | Promote DC01 and establish zones/records. Add lab DHCP only after isolation. | CL01 can query AD locator records and renew a lease where applicable. | Stop before domain join if DNS or system time is wrong. |
| 4. Access | Join CL01, create synthetic groups and apply policy to Pilot. Build FS01 and grant department access through groups. | Group Policy result shows intended scope. Reader can read only. Editor can modify synthetic files. | Restore configuration baseline and recheck effective access. |
| 5. Linux | Build LX01 with console recovery, SSH identity verification and test web service. | Confirm local listener and approved remote HTTP or SSH. | Keep console access. Revert specific network or service change. |
| 6. Recovery | Back up a known synthetic version independently. Protect the current source when restoring. | Hash/version, permitted access, age and duration verified. | Preserve original and test another known recovery point. |
| 7. Advanced pilot | Add FW01 and routed lab segments. Configure only required flows and relay where applicable. | Prove permitted and denied flows. Recheck directory and SSH separately. | Move disposable client back to Private-Lab and reapply saved settings. |
| 8. Handover | Run read-only reports and assemble records. | A second learner can reproduce a test and trace at least one failure. | Mark unverifiable claims and repeat the affected validation. |

## Addressing and firewall assumptions

| Zone | Subnet | Gateway at advanced stage | Members and role |
|---|---|---|---|
| Servers | 10.77.10.0/24 | 10.77.10.1 | DC01 .10, FS01 .20, LX01 .30 |
| Clients | 10.77.20.0/24 | 10.77.20.1 | CL01 on a test lease or deliberately assigned free static address |
| Administration | 10.77.30.0/24 | 10.77.30.1 | Managed operator guest; MON01 in this design only if approved |
| Recovery | 10.77.40.0/24 | 10.77.40.1 | Recovery target BK01 using separate credentials and reviewed access |

At the flat stage, use only the server subnet on the private switch and leave gateways blank. A tagged advanced design can use VLAN IDs 10, 20, 30 and 40. Alternatively build distinct private virtual switches and connect one routed interface per segment. Do not mix an assumed VLAN tag with an untagged NIC simply to make a connectivity test pass.

An advanced client scope can use 10.77.20.100–149 with gateway .1 for that subnet and DNS 10.77.10.10. Use DHCP relay only after creating and validating the destination scope and routing policy. Check authorization, subnet association and service reachability before interpreting a lease failure. Make sure no physical interface can receive the lab's DHCP traffic.

Write a documented policy for client access to DC01 and FS01 and administrator access to LX01. An actual AD domain requires multiple services and may require dynamic RPC where applicable. Consult Microsoft's role-specific port documentation and test the supported operation. A DNS-only allowance may support name lookup while policy processing or join still fails. Keep recovery traffic and recovery administration constrained by source, role and purpose. Consult [Microsoft AD firewall guidance](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/config-firewall-for-ad-domains-and-trusts).

## Acceptance worksheet

1. **Isolation:** Inspect the switch type on the host and record every attached guest and virtual switch. Check lab DHCP has no physical path.
2. **Addressing:** Record client adapter, prefix, lease source, DNS server and route. Verify it matches the current flat or advanced plan.
3. **Directory:** Resolve the locator record, verify domain membership and confirm the expected test sign-in. Record scope of the account used.
4. **Policy:** Capture resultant policy from CL01 and show the effect of the chosen pilot setting. Compare an out-of-scope case.
5. **File access:** Check reader and editor access under separate current sessions. Confirm both expected allow and deny behavior.
6. **Linux:** Verify the service on LX01 locally and from an approved source. Compare listener and transport evidence.
7. **Security:** Prove a blocked flow from the user segment and an allowed management flow from its approved segment. Keep the source and destination explicit.
8. **Recovery:** Restore an earlier test version to an alternate location. Confirm content hash, access, recovery duration and recovery point age.
9. **Automation:** Run the read-only inventory as the intended identity. Inspect output schema and one purposely controlled warning.
10. **Documentation:** Show architecture, build order, an incident narrative and the validated rollback for one change.

## Optional licensed branches

Cloud identity: design first on paper. Model a verified lab domain suffix and source ownership without trying to verify the reserved corp.example.test domain externally. Review test tenant entitlements and sync model, secure emergency access and keep the connector branch separate. Avoid syncing an actual employer directory.

Azure: state resource limits and approval before any creation. Record management scope, NSG, monitoring and teardown, including resources that can remain billable. The core office capstone is complete without an Azure subscription.

Intune: target only an eligible pilot group and disposable Windows device. Treat app assignment, compliance, enrollment and the device identity as separate pieces of evidence. Keep key values out of logs.

Configuration Manager: keep CM01 optional. Site prerequisites may include supported SQL Server, site components and WSUS for the software update point. A paper site, content flow and client log exercise are valid substitutes when lab hardware or licensing is unavailable.

Recovery software: a commercial backup exercise needs a valid license and supported platform. A synthetic independent file restore teaches the recovery test while leaving VM application-consistency, orchestration and retention mechanics to a suitable test environment.

## Handover order

Save the baseline evidence before retiring anything. Revert optional assignments before removing synthetic identities they reference. Remove only the dedicated VM and its matching lab artifacts after confirming recovery material does not depend on them. If a paid service was separately authorized, verify resource cleanup and remaining charges with the service owner. Preserve the final guide, public portfolio files and synthetic restore verification independently of the retired lab.
