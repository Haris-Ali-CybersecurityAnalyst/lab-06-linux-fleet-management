# Static Network Recovery

Server: secops
Interface: ens33
Static IP: 192.0.2.10/24
Gateway: 192.0.2.2
DNS: 192.0.2.2

## Diagnostics
ip -br address
ip route
resolvectl status ens33
sudo netplan get

## Emergency Rollback
Access the VMware console.
Remove /etc/netplan/99-lab06-static.yaml.
Validate with sudo netplan generate.
Apply with sudo netplan apply.
Identify the assigned DHCP address.
Verify SSH and firewall connectivity.

## Validation
Static address persisted after reboot.
Authorized Windows SSH access succeeded.
Unauthorized Desktop SSH packets were blocked.
