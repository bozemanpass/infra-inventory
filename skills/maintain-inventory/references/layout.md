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

Public services come first, because "how is that thing hosted?" is the most
common question the inventory gets. The table is the at-a-glance answer; each
service's own page is the full one.

```markdown
# Services

## Public services

Things we host that people outside can reach. Each has its own page answering
"how is that hosted?" in one place.

| Service | URL | Source repository | Hosted on | DNS zone (hosted at) | Deployment directory | Status | Last verified |
|---|---|---|---|---|---|---|---|
| [shop](shop.md) | https://shop.example.com | `example-org/shop` | compose on VM `web1` (<provider>, <account>) | `example.com` (<DNS provider>) | `~/deployments/shop` on `admin-pc` | Live | 2026-02-01 |
| [docs site](docs-site.md) | https://docs.example.com | `example-org/docs` | <static hosting> | `example.com` (<DNS provider>) | none; push to `main` | Live | 2026-02-01 |
| [newapp](newapp.md) | ? | `example-org/newapp` | ? | ? | ? | Planned | n/a |

## Infrastructure services

| Service | Where | Last verified | Notes |
|---|---|---|---|
| DNS for `example.com` | <provider> | 2026-02-01 | |
| Monitoring | <tool> on `server1` | 2026-02-01 | What it checks, who gets alerts |

## Retired

| Service | Was at | Retired | Notes |
|---|---|---|---|
```

Status is one of Planned, Live, Broken or Retired. A planned service gets a
row and a page as soon as it is known about, with `?` for what is undecided;
that way the page is filled in during the deployment instead of afterwards.
Temporary demos do not get rows; say in one line where they are served from.

### services/<name>.md

Every page asks the same questions in the same order, so a reader always
knows where to look and a missing answer is visible as a `?`. Copy an
existing page when adding a service.

```markdown
# shop

How it is hosted, in one place.

| Question | Answer |
|---|---|
| What is it? | One line a newcomer would understand |
| Status | Live |
| URL | https://shop.example.com |
| Source repository | `example-org/shop` on <host>, branch if not the default |
| Deployed version | Commit or tag, and the date it was deployed |
| Container images | Image names (not digests) |
| Hosted on | VM [`web1`](../virtual-machines.md): provider, account ([cloud.md](../cloud.md)), and how it runs there (compose project, k8s namespace, systemd unit) |
| Shares the host with | Other services on the same machine or cluster |
| DNS name | The record and what it points at |
| DNS zone | The zone, where it is hosted (provider and account), and where the parent domain is registered ([dns.md](../dns.md)) |
| TLS | Who issues the certificate, how it renews, current expiry |
| Data | Where its data lives, and whether it is backed up (and if not, that this is a decision) |
| Deploy tool | The tool or pipeline |
| Deployment directory | Machine and path of any spec or generated deployment files, and whether they are in git |
| How to operate it | The command to update or restart it |
| Access to the host | User, which key (by location, never the key), where the kubeconfig is |
| First deployed | Date |
| Last verified | Date, and what was checked (for example "answers HTTP 200") |

## Notes
- Anything a person redeploying this would need and could not guess:
  hand edits, coupling to another service, past incidents.
```

Use "none" where a question does not apply (a static site has no deployment
directory) so it reads as answered. Things worth flagging on a page: a
deployment directory that exists on one workstation only, credentials or
config shared with another service, and data that is not backed up.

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
