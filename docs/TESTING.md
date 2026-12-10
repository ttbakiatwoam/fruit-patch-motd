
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

## Layout regression test (no additional Python dependencies)

```bash
python3 tests/test-layout.py
```

All 14 demo profiles are checked, including Pomegranate's approved title wrapping.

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
- Original Ansible playbook syntax validation: PASS
- Updated Ansible playbooks: syntax checks and functional installation/removal passed inside a disposable ARM64 Kubernetes runner.
- Updated standalone regression tests and all 14 demo layout checks: PASS
- Full validation on the self-hosted ARM64 runner: PASS ([run 48651132516](https://github.com/ttbakiatwoam/fruit-patch-motd/actions/runs/48651132516)).
- Screenshot regeneration: PASS (14 individual demo images and the artwork gallery; existing committed screenshots were preserved).
- Functional Ansible validation: PASS ([run 48651554243](https://github.com/ttbakiatwoam/fruit-patch-motd/actions/runs/48651554243)). Installation, zero-change reinstallation, removal of the managed login hook, retention of shared files, and unchanged distribution MOTD component names, modes and symlink targets were verified.

## Testing Limitations

The Zsh regression test validates profile installation
and removal, not a live interactive Zsh SSH session.

The public Ansible playbooks were functionally tested on localhost within an ephemeral Linux ARM64 runner. This does not constitute testing every distribution or a live SSH deployment of the standalone repository playbooks.

## GitHub Actions

The validation workflow is triggered by pushes to master or manually dispatched from master on the maintainer-controlled runner label `kluster-personal-arm64`. It does not run automatically on public pull requests. Runner access must be configured separately. The ephemeral runner installs FIGlet, Pillow, Ansible, Zsh and DejaVu fonts before running all checks; missing dependencies now fail validation instead of skipping checks. A guarded localhost deployment test also runs inside the disposable Kubernetes runner.
