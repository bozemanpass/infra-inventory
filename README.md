# infra-inventory

Agent skills for creating and maintaining a computing and services inventory in git.

The inventory itself is a private git repository of Markdown tables that you
own: physical machines, network gear, virtual machines, cloud accounts,
domains and deployed services, plus a list of maintenance tasks by location.
These skills teach a coding agent how to build that inventory from what is
really out there and how to keep it true as things change. This repository
contains the method only, never anyone's data.

It is aimed at small organisations and serious home labs: tens of machines, a
few sites, a handful of cloud accounts, and nobody whose job is asset
management.

## Skills

| Skill | Use it to |
|---|---|
| `discover-assets` | Build the first baseline or audit one area: scan networks, read router leases and neighbour tables, collect server facts, list cloud accounts and costs, trace what CI creates, reconcile domain registrations. Read-only throughout. |
| `maintain-inventory` | Keep it current: update a record after a change, retire things, track maintenance tasks by location, and answer questions from the inventory. |

## What you say

- "I've lost track of what we run. Help me build an inventory in this repo."
- "Scan the office subnet and compare it with the inventory."
- "What's in this cloud account, and what is it costing us?"
- "Please update the inventory record for this."
- "What are the maintenance tasks for the office?"
- "When do our domains expire?"

## Install

In Claude Code:

```
/plugin marketplace add bozemanpass/infra-inventory
/plugin install infra-inventory@infra-inventory
```

To let the agent find your inventory from any project, tell it where the
repository is, for example with a line in your `CLAUDE.md`:

```
The infrastructure inventory is at ~/projects/inventory.
```

## What the inventory looks like

```
inventory/
  README.md            scope, conventions, open items by location
  bare-metal.md        servers (with storage) and workstations
  network.md           sites, subnets, routers, switches, access points, links
  virtual-machines.md
  services/            one page per public service ("how is that hosted?"), plus an index
  cloud.md             one section per provider account
  dns.md               domains, registrars, expiry, subzones
  other-devices.md     printers, cameras, IoT, unidentified
```

The conventions are few: `?` for unknown and `(?)` for a guess, a "last
verified" date on every row, no secrets in the repository, and retired things
are moved to a "Retired" table instead of erased. The full templates are in
[`skills/maintain-inventory/references/layout.md`](skills/maintain-inventory/references/layout.md).

## How discovery behaves

- It is read-only. It does not use `sudo`, change configuration, or fix what
  it finds; problems become open items for you to act on.
- It asks before scanning, and only scans what you say is yours.
- Credentials stay in files on your machine. It asks for read-only tokens and
  reminds you to revoke them afterwards.
- It tells you what it could not determine. Scans find addresses and ports;
  names, owners and purposes come from you.

## Repository layout

```
.claude-plugin/plugin.json        plugin manifest
.claude-plugin/marketplace.json   lets this repository be added as a marketplace
skills/maintain-inventory/        SKILL.md, references/layout.md
skills/discover-assets/           SKILL.md, references/, scripts/facts.sh
```

`scripts/facts.sh` is a read-only fact collector for one Linux host, usable on
its own: `ssh user@host 'sh -s' < skills/discover-assets/scripts/facts.sh`.

## License

AGPL-3.0. See [LICENSE](LICENSE).
