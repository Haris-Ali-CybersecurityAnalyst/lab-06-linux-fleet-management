# Enterprise Firewall Recovery Runbook

## Incident
Authorized administrator cannot access the Linux server.

## Investigation
- Verify administrator source IP.
- Inspect UFW rules.
- Verify SSH service availability.
- Review firewall and authentication logs.

## Emergency Recovery
- Access the VMware console.
- Temporarily disable UFW if necessary.
- Correct the management access rule.
- Re-enable UFW.
- Verify authorized SSH connectivity.

## Security Policy
- Default deny incoming.
- Default allow outgoing.
- SSH restricted to 192.0.2.1.
- Ed25519 authentication required.
- Password and direct root login prohibited.
