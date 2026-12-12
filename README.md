category: Packages & Patching
script number: CFG-0701.001

# CFG-0701.001: unattended-upgrades

## Project Summary
Idempotently configures Debian 13 unattended security upgrades and audits reboot-required state. Distributed as a named Git submodule (`submodules/CFG-0701.001-unattended-upgrades`) within [`Kdacones94/Debian-Systemd-Example-Services`](https://github.com/Kdacones94/Debian-Systemd-Example-Services.git) for Debian 13 (Trixie).

## Package Dependencies
Required Debian packages for this submodule and runtime service:

| Package | Role & Purpose |
| :--- | :--- |
| `unattended-upgrades` | Required runtime/tooling package for `CFG-0701.001` |
| `apt-listchanges` | Required runtime/tooling package for `CFG-0701.001` |
| `apt` | Required runtime/tooling package for `CFG-0701.001` |
| `coreutils` | Required runtime/tooling package for `CFG-0701.001` |
| `systemd` | Required runtime/tooling package for `CFG-0701.001` |

## Directory Structure
```text
submodules/CFG-0701.001-unattended-upgrades/
├── bin/
│   └── CFG-0701.001-unattended-upgrades.sh          # Main idempotent administration script
├── systemd/
│   ├── CFG-0701.001-unattended-upgrades.service     # Hardened oneshot systemd service unit
│   └── CFG-0701.001-unattended-upgrades.timer       # Recurring systemd timer unit
├── metadata/
│   ├── manifest.json             # Submodule metadata and dependencies
│   └── MANIFEST.sha256           # SHA-256 checksums of repository files
├── .env.example                  # Default environment variable template
├── .gitignore                    # Git ignore patterns
├── CHANGELOG.md                  # Release changelog
├── LICENSE                       # MIT License
└── README.md                     # Submodule documentation
```

## File Descriptions & Target Locations
| Repository File | Installed Path on Debian | Purpose |
| :--- | :--- | :--- |
| `bin/CFG-0701.001-unattended-upgrades.sh` | `/usr/local/sbin/CFG-0701.001-unattended-upgrades.sh` | Idempotent Bash script (`0750`). |
| `systemd/CFG-0701.001-unattended-upgrades.service` | `/etc/systemd/system/CFG-0701.001-unattended-upgrades.service` | Hardened `oneshot` service (`0644`). |
| `systemd/CFG-0701.001-unattended-upgrades.timer` | `/etc/systemd/system/CFG-0701.001-unattended-upgrades.timer` | Recurring `systemd` timer (`daily`, `0644`). |
| `.env.example` | `/etc/default/CFG-0701.001-unattended-upgrades` | Configuration overrides (`0640`). |

## Setup Instructions
```bash
git submodule add https://github.com/Kdacones94/CFG-0701.001-unattended-upgrades.git submodules/CFG-0701.001-unattended-upgrades
sudo install -m 0750 bin/CFG-0701.001-unattended-upgrades.sh /usr/local/sbin/
sudo install -m 0640 .env.example /etc/default/CFG-0701.001-unattended-upgrades
sudo install -m 0644 systemd/CFG-0701.001-unattended-upgrades.* /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now CFG-0701.001-unattended-upgrades.timer
```
