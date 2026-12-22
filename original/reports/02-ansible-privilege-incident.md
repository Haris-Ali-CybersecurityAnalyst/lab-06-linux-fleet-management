# INC-LNX-002 - Ansible Privilege Escalation Timeout

## Incident
Ansible timed out waiting for the privilege escalation prompt.

## Investigation
SSH connectivity was previously successful.
APP-01 used sudo-rs 0.2.13.
Both sudo and sudo.ws worked interactively.

## Corrective Action
Configured ansible_become_exe=/usr/bin/sudo.ws
for APP-01 in the Ansible inventory.

## Validation
Remote privileged command returned uid=0(root).
The original inventory was backed up.
Password authentication for sudo was retained.
SSH and firewall policies remained unchanged.

## Conclusion
A host-specific sudo compatibility workaround succeeded.
The exact internal prompt-handling defect was not independently proven.
