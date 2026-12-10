# Fruit Patch MOTD

A lightweight, colorful, dynamic Message of the Day for Linux servers, Home Labs, Kubernetes clusters, and AI compute nodes.

[![Buy Me a Coffee](https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png)](https://buymeacoffee.com/attwoam)

## Features

- Compact 80-column terminal layout
- Customizable ASCII artwork and color palettes
- ARM64 and AMD64 support
- Kubernetes and AI infrastructure statistics
- CPU temperature, memory, storage, and uptime
- Ubuntu package, security, and release upgrade information
- Ansible deployment
- No network requests during MOTD rendering

## Quick start

On Linux, clone the repository and invoke the installer with Bash:

```bash
git clone https://github.com/ttbakiatwoam/fruit-patch-motd.git
cd fruit-patch-motd
bash install.sh
```

Reconnect over SSH. No root permission is required for the standalone installer.
Install FIGlet for large ASCII titles; it is optional. For fleet deployments, see the [Ansible guide](docs/INSTALLATION.md) and [example inventory](examples/inventory.yml).

## Licensing

Free for personal, noncommercial Home Lab use under the [At Two Am Home Lab License](LICENSE). Commercial use requires a separate paid license; see [commercial licensing](COMMERCIAL-LICENSE.md). This is source-available software, not OSI open-source software. Donations are optional and do not grant commercial rights.

## Support the Project

If this project has made your terminal a little more interesting, consider [buying me a coffee](https://buymeacoffee.com/attwoam).

Built and maintained by [At Two Am](https://github.com/ttbakiatwoam).

## Screenshots

### Kubernetes Worker — Fuji

![Fuji MOTD](screenshots/fuji.png)

### AI Compute — Pomegranate

![Pomegranate MOTD](screenshots/pomegranate.png)

### Artwork Gallery

![Fruit Patch artwork gallery](screenshots/artwork-gallery.png)

All screenshots use fictional demonstration data.
See [Screenshot Documentation](docs/SCREENSHOTS.md) for reproduction instructions.

## Documentation

- [Installation and removal](docs/INSTALLATION.md)
- [Customization](docs/CUSTOMIZATION.md)
- [Development environment](docs/DEVELOPMENT.md)
- [Screenshot generation](docs/SCREENSHOTS.md)

- [Home Lab License](LICENSE)
- [Commercial Licensing](COMMERCIAL-LICENSE.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Project history](docs/HISTORY.md)
- [Testing](docs/TESTING.md)
- [Attribution](NOTICE.md)
- [Changelog](CHANGELOG.md)
