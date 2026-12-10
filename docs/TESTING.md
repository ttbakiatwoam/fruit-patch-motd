
# Testing

Fruit Patch MOTD was originally developed and tested
using Ubuntu 24.04 LTS on ARM64 and AMD64 hardware.

## Syntax Validation

```bash
bash -n install.sh
bash -n uninstall.sh
bash -n Ansible/files/motd/motd.sh
bash -n tests/test-installation.sh
```

## Installation Regression Tests

Execute on Linux:

```bash
bash tests/test-installation.sh
```

Tests operate within temporary home directories and
do not modify production user configurations.

The tests validate:

- Bash and Zsh profile installation
- Installation idempotency
- Existing configuration preservation
- Uninstallation
- Custom artwork preservation
- Modified artwork preservation

## Ansible Validation

```bash
ansible-playbook Ansible/configure-motd.yml --syntax-check
ansible-playbook Ansible/remove-motd.yml --syntax-check
```

## Screenshot and Layout Validation

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.txt
.venv/bin/python scripts/render-screenshots.py
```

The screenshot generator verifies that every rendered
MOTD row occupies exactly 80 characters.

## Initial Release Test Results

Date: 2026-12-10

- Standalone installer regression tests: PASS
- Standalone uninstaller regression tests: PASS
- Bash and Zsh profile tests: PASS
- Ansible playbook syntax validation: PASS

## Testing Limitations

The Zsh regression test validates profile installation
and removal, not a live interactive Zsh SSH session.

The public Ansible playbooks require separate
functional deployment testing.
