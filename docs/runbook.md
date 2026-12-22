# Operations runbook

## Drift was found

1. Read the diff from `check_drift.sh`. Do not repair it yet.
2. Find who made the change: `sudo ausearch -k privilege -k identity -i --start today`. The `auid` field holds the original login, even after `sudo`.
3. If the change was right, add it to the role. If not, continue.
4. Repair one server first: `ansible-playbook site.yml --limit srv-01`.
5. Run the drift check again and expect status 0.

## Locked out of SSH

1. Open the VM console.
2. Check the configuration: `sudo sshd -t`.
3. Check the firewall: `sudo ufw status numbered`. Your address must be inside `admin_cidr`.
4. As a last step, move `/etc/ssh/sshd_config.d/10-baseline.conf` away and run `sudo systemctl reload ssh`. Correct the role before the next run.

## The status service keeps restarting

```bash
systemctl status fleet-status.service
journalctl -u fleet-status.service --since "15 min ago"
systemctl reset-failed fleet-status.service    # after five failures in a minute
```

A `status=31/SYS` result means that the system call filter blocked something. Find the call in the journal before you relax the filter.

## Prove that recovery works

```bash
sudo systemctl kill --signal=SIGKILL fleet-status.service
sleep 3 && curl -fsS http://127.0.0.1:8000/health
```

`uptime_seconds` should be close to zero.

## Someone's access looks wrong

```bash
id carol
getfacl /srv/project
sudo python3 access_test.py
```

Look at the `mask` line first. It limits every named group, and a plain `chmod` can change it without warning.
