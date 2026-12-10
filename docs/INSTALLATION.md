# Installation

## Requirements

- Linux (ARM64 or AMD64)
- Bash 4 or newer
- Bash or Zsh login shell for standalone installations
- FIGlet (optional, recommended)
- Ansible for centralized deployment (optional)

Originally tested on Ubuntu 24.04 LTS. Other Linux
distributions may provide fewer system statistics.

## Clone the Repository

```bash
git clone https://github.com/ttbakiatwoam/fruit-patch-motd.git
cd fruit-patch-motd
```

## Standalone Installation

```bash
bash install.sh
```

Reconnect via SSH to display the MOTD.

The standalone installer preserves existing artwork on repeat installation.
It operates without root privileges
and preserves the user's existing login shell.

### Optional Ubuntu/Debian Dependencies

```bash
sudo apt install figlet lm-sensors pciutils
```

## Ansible Installation

Copy [the example inventory](../examples/inventory.yml) and replace its documentation-only address and username. The Ansible playbook supports Debian-family Linux with Bash login shells. Zsh users should use the standalone installer.

```bash
ansible-playbook -i inventory.yml Ansible/configure-motd.yml
```

To test a single host first:

```bash
ansible-playbook -i inventory.yml Ansible/configure-motd.yml --limit myserver
```

The Ansible deployment requires privilege escalation for
system-wide files and package installation.

## Uninstallation

For standalone installations, run from the original checkout:

```bash
bash uninstall.sh
```

For Ansible-managed installations:

```bash
ansible-playbook -i inventory.yml Ansible/remove-motd.yml
```

The Ansible removal playbook removes the user's login
integration while retaining shared MOTD files.

## Distribution Notifications

Both installation methods preserve existing distribution-managed
MOTD and security notifications.

Administrators may customize those separately according
to their infrastructure requirements.

## Support

https://buymeacoffee.com/attwoam
