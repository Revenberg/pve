# pve

Automation helpers for Proxmox and Ansible host onboarding.

## Contents

- `scripts/connect-pve.sh` - Connect to the PVE host using key auth or password fallback.
- `scripts/install-ansible-debian.sh` - Install Ansible on Debian-based hosts.
- `scripts/vm-ip-map.sh` - Map running VMs to MAC and IPv4 from neighbor table.
- `scripts/generate-hosts-ini.sh` - Generate Ansible inventory from `vm-ip-map.sh` output.
- `ansible/` - Test role and playbook to validate connectivity to all hosts.

## Quick start

```bash
chmod +x scripts/*.sh
./scripts/connect-pve.sh
```

Generate inventory and run connectivity test:

```bash
./scripts/generate-hosts-ini.sh
ansible-playbook -i ansible/inventories/hosts.ini ansible/test-connect.yml
```
