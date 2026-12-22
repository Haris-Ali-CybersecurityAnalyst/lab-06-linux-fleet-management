![Linux Fleet Management and Security](assets/banner.png)

# Linux Fleet Management and Security

![Status](https://img.shields.io/badge/status-completed-2ea44f)
[![Checks](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-06-linux-fleet-management/actions/workflows/checks.yml/badge.svg)](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-06-linux-fleet-management/actions/workflows/checks.yml)

Two Ubuntu 26.04 servers with SSH and firewall hardening, a tested access model, a service that restarts itself, audit rules, and Ansible drift detection.

> [!NOTE]
> **How to read this repository.** [`original/`](original/) holds the playbook, configuration, scripts, incident reports and runbooks used in the lab. [`evidence/`](evidence/) holds what the lab recorded. Account names, IDs and addresses were removed or replaced before publication, and [`evidence/README.md`](evidence/README.md) says how. The rest of the code is a separate reference version, prepared for publication after the lab.

## Architecture

![Fleet architecture](assets/architecture.png)

## Recorded results

![Recorded results](assets/results.png)

| Test | Result | Log |
|---|---|---|
| Access-control tests | 14/16 at first, then **16/16** | [first](evidence/logs/09-access-control-assessment.txt), [second](evidence/logs/11-access-control-validation-v2.txt) |
| Ansible baseline on APP-01 | 4 changes, then **0** on the second run | [first](evidence/logs/16-baseline-deployment.txt), [second](evidence/logs/17-idempotency-test.txt) |
| Drift | Found, repaired, then 0 changes | [found](evidence/logs/19-drift-detection.txt), [repaired](evidence/logs/20-automated-remediation.txt), [checked](evidence/logs/21-post-remediation-validation.txt) |
| Service killed on purpose | Restarted 3 seconds later | [log](evidence/logs/13-final-service-verification.txt) |
| SSH from an unapproved machine | Blocked | [log](evidence/logs/22-app01-firewall-validation.txt) |
| Fixed address after a reboot | Kept | [log](evidence/logs/08-static-network-validation.txt) |

The playbook managed **one** server, APP-01. SECOPS was the control node, and it held the access model, the audit rules and the test service.

## Problems found and solved

**Two access tests failed, and the permissions were right.** The first script asked `test -w` whether users could write. It said no for two users who could. The [second script](original/scripts/02-access-control-validation.sh) opens the file as that user, and all 16 tests passed with no permission changed. The exact fault in the first method was not proven. ([report](original/reports/01-access-control-incident.md))

**Ansible could log in but not become root.** APP-01 used `sudo-rs`, and Ansible stopped while waiting for its password prompt. Pointing Ansible at the classic `sudo.ws` for that host fixed it, with the password still required. ([report](original/reports/02-ansible-privilege-incident.md))

**Still open: the health check just after a restart.** In the [final check](evidence/logs/23-final-operational-verification.txt), the application refused a connection right after a manual restart. A start-up delay is likely, but it was not tested again.

## What the reference baseline does

The reference version applies these controls to every server from Ansible.

| Role | Applies |
|---|---|
| [`ssh`](ansible/roles/ssh/tasks/main.yml) | Keys only, no root login, named users, configuration checked before reload |
| [`firewall`](ansible/roles/firewall/tasks/main.yml) | Default deny, management traffic from one network |
| [`access`](ansible/roles/access/tasks/main.yml) | Groups, setgid directory, access and default ACLs, restricted sudo |
| [`audit`](ansible/roles/audit/files/50-baseline.rules) | Four rules for identity, privilege and SSH changes |
| [`service`](ansible/roles/service/templates/fleet-status.service.j2) | Hardened systemd service, crash recovery and a health check every minute |

## Test access, not permissions

The reference version keeps the lesson from the failed tests.

Groups, setgid, ACL entries and the ACL mask all affect the result, so `ls -l` can mislead. [`scripts/access_test.py`](scripts/access_test.py) switches to each user and tries the operation.

| User | Group | List | Read | Write | Create |
|---|---|:---:|:---:|:---:|:---:|
| alice, bob | engineers | Yes | Yes | Yes | Yes |
| carol | auditors | Yes | Yes | No | No |
| dave | none | No | No | No | No |

The probe file is created by *alice*, so the test also proves that new files inherit the group and the ACLs.

## Use the reference version

```bash
pip install -r requirements.txt
# Edit ansible/inventory/hosts.yml and ansible/group_vars/all.yml first.
cd ansible
ansible-playbook site.yml --ask-become-pass
ansible-playbook site.yml --ask-become-pass        # second run: changed=0
../scripts/check_drift.sh --ask-become-pass        # 0 = none, 1 = drift, 2 = check failed
```

Then, on a server: `sudo python3 access_test.py`.

> [!WARNING]
> The SSH role allows only the account in `ansible_user`. Keep a second session or a console open during the first run.

## A problem worth knowing: Ansible and sudo-rs

Ubuntu 25.10 and later use `sudo-rs` as the default `sudo`. Its password prompt can differ from the one Ansible waits for, and the play then stops with a privilege escalation timeout ([ansible#85837](https://github.com/ansible/ansible/issues/85837)). In this lab, pointing `become_exe` at the classic binary, `sudo.ws`, fixed it. On Ubuntu 24.04 and earlier, delete that line from [`ansible.cfg`](ansible/ansible.cfg).

## Repository map

| Path | Purpose |
|---|---|
| [`original/`](original/) | **Playbook, systemd units, audit rules, scripts, reports and runbooks from the lab** |
| [`evidence/`](evidence/) | All 24 logs |
| [`ansible/`](ansible/) | Reference playbook, roles and example inventory |
| [`scripts/check_drift.sh`](scripts/check_drift.sh) | Reports drift and changes nothing |
| [`scripts/access_test.py`](scripts/access_test.py) | Real access tests for every user |
| [`docs/runbook.md`](docs/runbook.md) | Drift, lockout, service and audit procedures |

## Limits

- The reference `access` role and its test were run on Ubuntu 24.04. The other roles pass `ansible-lint`, and the systemd units pass `systemd-analyze verify`, but this version has not been applied to a full server.
- Two servers show the method, not how it behaves at scale.

## Related labs

- [Lab 07: High-Availability Linux](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-07-high-availability-linux) runs a public service on the same kind of baseline.
- [Lab 08: Observability](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-08-enterprise-observability) adds metrics to the fleet.

---

**Haris Ali** · [GitHub](https://github.com/Haris-Ali-CybersecurityAnalyst) · [LinkedIn](https://www.linkedin.com/in/harisali-infosec) · [All labs](https://github.com/Haris-Ali-CybersecurityAnalyst/cybersecurity-labs-portfolio)
