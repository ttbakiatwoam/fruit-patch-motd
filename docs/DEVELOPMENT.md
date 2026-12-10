# Development Environment

## Original Development Environment

Fruit Patch MOTD was developed and tested using:

- Apple Silicon MacBook Pro
- macOS
- iTerm2
- Fish 4.9.3 as the developer's interactive shell
- Homebrew
- Ansible Core 2.22.0
- Python 3.15.2
- Git and GitHub
- Ubuntu 24.04 LTS
- Bash 5.2.21 on Linux
- ARM64 and AMD64 hardware
- K3s Kubernetes clusters

## Shell Compatibility

The developer uses Fish locally, but Fish is not
required to install, develop, deploy, or use this project.

- Installation scripts must use Bash.
- Documentation commands must support Bash and Zsh.
- The MOTD engine requires Bash 4 or newer.
- Fish must not be a runtime dependency.
- Existing user login shells must not be changed.
- iTerm2 is not required.

## macOS Development Dependencies

    brew install bash figlet

## Previewing the MOTD

From the repository root:

    bash_bin="$(brew --prefix bash)/bin/bash"
    "$bash_bin" Ansible/files/motd/motd.sh --demo fuji

On Linux:

    bash Ansible/files/motd/motd.sh --demo fuji

Demo mode uses fictional infrastructure statistics
and documentation-only IP addresses.

## Production Environment

The original implementation was deployed on
Ubuntu 24.04 LTS across Raspberry Pi ARM64 systems
and AMD64 compute nodes.