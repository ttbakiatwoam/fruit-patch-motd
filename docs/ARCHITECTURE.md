
# Architecture

Fruit Patch MOTD is a lightweight Bash-based system
information renderer designed for interactive SSH sessions.

## Design Principles

- No persistent background process.
- No external API requests during rendering.
- No changes to the user's default shell.
- No interference with noninteractive SSH commands.
- Independent artwork, configuration, and rendering.
- ARM64 and AMD64 compatibility.
- Preserve distribution-managed security notifications.

## System Data Sources

| Information | Source |
|---|---|
| Hostname | hostname |
| Username | id |
| IP address | iproute2 |
| Previous login | last |
| Uptime | /proc/uptime |
| Memory | free |
| Storage | df |
| CPU temperature | Linux thermal interfaces, vcgencmd, sensors |
| Architecture | uname |
| Kubernetes | k3s |
| Package updates | Ubuntu update-notifier cache |
| Release upgrades | Ubuntu release-upgrader cache |
| Restart required | /var/run/reboot-required |
| NVIDIA GPU | nvidia-smi |
| AI services | systemctl |

## Rendering

The renderer uses a fixed 80-column frame with ANSI
colors, separate ASCII artwork, FIGlet titles, and
two-column system statistics.

## Update Information

Ubuntu's existing APT hooks and systemd timers maintain
the package and release upgrade caches.

Fruit Patch MOTD reads this cached information instead
of performing package updates during SSH login.

## Installation

Standalone installations use the user's home directory.

Ansible installations use shared, root-owned application
files with individual user login hooks.

## Demo Mode

Demo mode bypasses live system statistics and uses
fictional values for documentation, layout validation,
and screenshot generation.

## Privacy

No telemetry or analytics are collected.
System information is displayed locally to the user.

## Known Limitations

- Long FIGlet hostnames may wrap.
- Non-Ubuntu systems may not provide update information.
- AI statistics can increase the terminal height.
- GPU utilization and VRAM statistics currently require
  a working NVIDIA management interface.
- Cached update information may become stale.
