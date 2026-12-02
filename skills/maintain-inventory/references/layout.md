# Inventory layout: files, tables and columns

Starter templates for each file. Names, addresses and dates in the examples
are placeholders (`example.com`, `192.0.2.x`, `10.0.0.x`). Add a column when a
kind of fact recurs; drop one that is always empty. Keep "Last verified" and
"Notes" as the last two columns everywhere they appear.

## README.md

```markdown
# inventory

Inventory of machines, network gear and deployed services that <organisation>
is responsible for.

**Out of scope:** <what is deliberately excluded, and where it is tracked instead>

## Contents

| File | What |
|---|---|
| [bare-metal.md](bare-metal.md) | Physical servers and workstations |
| [network.md](network.md) | Locations, subnets, routers, switches, wifi access points, links between sites |
| [virtual-machines.md](virtual-machines.md) | VMs, cloud and self-hosted |
| [services/](services/README.md) | Deployed applications and services |
| [cloud.md](cloud.md) | Cloud provider accounts: purpose, cost, what is in them |
| [dns.md](dns.md) | Domains and DNS zones |
| [other-devices.md](other-devices.md) | Printers, cameras, IoT, and anything not yet identified |

## Conventions

- `?` means unknown; `(?)` after a value means a guess that needs confirming.
- **Last verified** is the date someone (or a scan) last confirmed the row is
  true. **Last updated** is when the OS or firmware was last patched.
- No credentials, tokens or private keys in this repo, ever. Say where a
  secret lives, not what it is.
- Dates are ISO (`YYYY-MM-DD`).

## Baseline

<One paragraph: when the baseline was taken, from which sources (scans, DHCP
leases, device output, SSH, account listings), and what was not covered.>

## Open items

Maintenance tasks and follow-ups, one row per location.
Locations: <site names>, Cloud, Provider, Other.

| Location | Item | Asset | Raised | Notes |
|---|---|---|---|---|
```

## bare-metal.md

```markdown
# Bare metal machines

## Servers

| Name | Location | Role | Hardware | OS | IP | MAC | BMC / IPMI | Last updated | Last verified | Notes |
|---|---|---|---|---|---|---|---|---|---|---|
| server1 | Office | File server, backups | Vendor board, CPU (cores), RAM; disks in brief | Ubuntu 24.04.2, kernel 6.8.0-50 | 10.0.0.10 (`server1.example.com`) | aa:bb:cc:00:00:01 | 10.0.0.11 | 2026-01-15 | 2026-02-01 | SSH on port 22 as `admin`. Reboot pending. |

## Storage

### server1

| Device | Disk | Size | Type | Filesystem | Mounted at | Used | Notes |
|---|---|---|---|---|---|---|---|
| sda | Vendor model (12 TB) | 10.9T | HDD | ext4 | `/home` | 5.7T of 11T (56%) | |

<One line on redundancy: RAID level, LVM spanning, or "every filesystem on a single disk".>

## Workstations

| Name | Location | User | Hardware | OS | IP | MAC | Last updated | Last verified | Notes |
|---|---|---|---|---|---|---|---|---|---|
```

Record unmounted and spare disks too; they are the ones people forget.

## network.md

```markdown
# Network

## Locations and subnets

Location codes used in device names: `off` = office, ...

| Location | Subnet | Purpose | Gateway | Notes |
|---|---|---|---|---|

## Provider allocations

| Block | Use | Notes |
|---|---|---|

Internet access:

| Provider | Location | Public address | Notes |
|---|---|---|---|

## Routers

| Name | Location | Model | OS | IP | MAC | Role | Last updated | Last verified | Notes |
|---|---|---|---|---|---|---|---|---|---|

## Switches

| Name | Location | Model | OS / firmware | IP | MAC | Last updated | Last verified | Notes |
|---|---|---|---|---|---|---|---|---|

## Wifi access points

| Name | Location | Model | OS / firmware | IP | MAC | Last updated | Last verified | Notes |
|---|---|---|---|---|---|---|---|---|

## Links between sites

| Hop | IP | Device | Location | Last verified | Notes |
|---|---|---|---|---|---|
```

Put model and serial number together in "Model". For a managed switch, a port
map (port, label, link up or down) is worth a small table of its own. Keep
this file to what exists; a description of how the network is designed
(routing, tunnels, failover) belongs in separate documentation.

## virtual-machines.md

```markdown
# Virtual machines

| Name | Provider / host | Location | Size | OS | IP | Role | Created | Last updated | Last verified | Notes |
|---|---|---|---|---|---|---|---|---|---|---|
| web1 | <provider>, account `ops@example.com` ([cloud.md](cloud.md)) | region | plan: vCPU, RAM, disk (cost/month) | Ubuntu 24.04 | 192.0.2.10 (`web1.example.com`) | Hosts [shop](services/shop.md) | 2025-06-01 | 2026-01-20 | 2026-02-01 | How to log in. Backups: yes/no, and why. |
```

Short-lived VMs created by CI are not rows here; describe the pattern once in
`cloud.md`.

## services/README.md

```markdown
# Services

| Service | URL | Runs on | Status | Last verified |
|---|---|---|---|---|
| [shop](shop.md) | https://shop.example.com | VM `web1` | Live | 2026-02-01 |

## Infrastructure services

| Service | Where | Last verified | Notes |
|---|---|---|---|
| DNS for `example.com` | <provider> | 2026-02-01 | |
| Monitoring | <tool> on `server1` | 2026-02-01 | What it checks, who gets alerts |

## Retired

| Service | Was at | Retired | Notes |
|---|---|---|---|
```

### services/<name>.md

```markdown
# shop

| Field | Value |
|---|---|
| Status | Live |
| URL | https://shop.example.com |
| Runs on | VM [`web1`](../virtual-machines.md), how (compose, k8s namespace, systemd unit) |
| Components | containers or processes, with image names |
| Deployed version | commit or tag, and the date |
| Source | repository |
| TLS | how certificates are issued and renewed |
| Storage | where its data lives; whether it is backed up |
| Deploy tool | the command, and where its config or deployment directory is kept |
| First deployed | date |
| Last verified | date |

## Notes
- Anything a person redeploying this would need and could not guess.
```

## cloud.md

One `##` section per account.

```markdown
# Cloud accounts

## <Provider>: `<account login>` (<what it is for>)

Listed on <date> with <how>. The credential is kept in <where>.

| Field | Value |
|---|---|
| Purpose | |
| Cost | last three months |
| Breakdown | the lines that make up the bill |

### Compute
| Resource | Count | Notes |

### Storage, snapshots and backups
| Name | Created | Size | Region | Notes |

### DNS zones
| Zone | Delegated here? | Records | Notes |

### Access
| Identity | Sign-in | Access keys | Notes |

### Transient use by CI jobs
| Repository | Workflow | Runs | Resources it creates | Also uses |
```

Record zero counts too ("Load balancers: 0"), so a reader knows it was
checked. Say "delegated here?" for every zone: a zone that the registrar does
not point at is not what the internet sees.

## dns.md

```markdown
# Domains and DNS zones

## Registered domains

### At <registrar>

| Domain | Registered | Expires | Auto-renew | Locked | DNS hosted at | Used for | Notes |
|---|---|---|---|---|---|---|---|

Deliberately allowed to expire:

| Domain | Registered | Expired | Used for | Notes |
|---|---|---|---|---|

## Subzones

| Subzone | Parent hosted at | Subzone hosted at | Used for |
|---|---|---|---|
```

"Used for" includes "parked, kept deliberately". Per-record detail stays in
the account's section of `cloud.md`.

## other-devices.md

```markdown
# Other devices

Everything else seen on the networks, kept so a future scan can tell new
devices from known ones.

## Printers
| Name | Location | Model | IP | MAC | Notes |

## Cameras
| Name | Location | Model | Firmware | IP | MAC | Notes |

## Power
| Name | Location | Model | IP | MAC | Notes |

## Consumer and IoT devices
| Device | Hostname | IP | MAC | Notes |

## Phones and watches
Not tracked individually (randomised MACs). <One line on what is typical.>

## Unidentified
| IP | MAC | Clue | Notes |
```
