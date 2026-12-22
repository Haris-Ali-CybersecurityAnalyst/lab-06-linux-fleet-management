![Linux Fleet Management and Security](assets/banner.png)

# Linux Fleet Management and Security

![Status](https://img.shields.io/badge/status-completed-2ea44f)
[![Checks](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-06-linux-fleet-management/actions/workflows/checks.yml/badge.svg)](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-06-linux-fleet-management/actions/workflows/checks.yml)

Two Ubuntu servers managed as one fleet with Ansible: SSH and firewall hardening, a tested access model, a self-healing service, audit rules, and drift detection.

> [!NOTE]
> **How to read this repository.** The results are the ones recorded in the original lab. The code is a clean reference version of the design, prepared for publication with example names and addresses. It is not an export of the original environment. Lab evidence is listed in [`evidence/`](evidence/) and is added only after it has been sanitised.

## Architecture

![Fleet architecture](assets/architecture.png)

## Recorded results

![Recorded results](assets/results.png)

| Test | Result |
|---|---:|
| Access-control tests | 16/16 |
| Servers managed by Ansible | 2/2 |
| Changes on a repeated run | 0 |
| Evidence logs kept | 24 |

The configuration survived a reboot, and SSH from an unapproved source was blocked. Ansible detected and repaired configuration drift.

## What the baseline does

| Role | Applies |
|---|---|
| [`ssh`](ansible/roles/ssh/tasks/main.yml) | Keys only, no root login, named users, configuration checked before reload |
| [`firewall`](ansible/roles/firewall/tasks/main.yml) | Default deny, management traffic from one network |
| [`access`](ansible/roles/access/tasks/main.yml) | Groups, setgid directory, access and default ACLs, restricted sudo |
| [`audit`](ansible/roles/audit/files/50-baseline.rules) | Four rules for identity, privilege and SSH changes |
| [`service`](ansible/roles/service/templates/fleet-status.service.j2) | Hardened systemd service, crash recovery and a health check every minute |

## Test access, not permissions

Groups, setgid, ACL entries and the ACL mask all affect the result, so `ls -l` can mislead. [`scripts/access_test.py`](scripts/access_test.py) switches to each user and tries the operation.

| User | Group | List | Read | Write | Create |
|---|---|:---:|:---:|:---:|:---:|
| alice, bob | engineers | Yes | Yes | Yes | Yes |
| carol | auditors | Yes | Yes | No | No |
| dave | none | No | No | No | No |

The probe file is created by *alice*, so the test also proves that new files inherit the group and the ACLs.

## Use it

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
| [`ansible/`](ansible/) | Playbook, roles and example inventory |
| [`scripts/check_drift.sh`](scripts/check_drift.sh) | Reports drift and changes nothing |
| [`scripts/access_test.py`](scripts/access_test.py) | Real access tests for every user |
| [`docs/runbook.md`](docs/runbook.md) | Drift, lockout, service and audit procedures |
| [`evidence/`](evidence/) | Evidence register |

## Limits

- The reference `access` role and its test were run on Ubuntu 24.04. The other roles pass `ansible-lint`, and the systemd units pass `systemd-analyze verify`, but this version has not been applied to a full server.
- Two servers show the method, not how it behaves at scale.

## Related labs

- [Lab 07: High-Availability Linux](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-07-high-availability-linux) runs a public service on the same kind of baseline.
- [Lab 08: Observability](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-08-enterprise-observability) adds metrics to the fleet.

---

**Haris Ali** · [GitHub](https://github.com/Haris-Ali-CybersecurityAnalyst) · [LinkedIn](https://www.linkedin.com/in/harisali-infosec) · [All labs](https://github.com/Haris-Ali-CybersecurityAnalyst/cybersecurity-labs-portfolio)
