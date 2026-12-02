---
name: maintain-inventory
description: >-
  Keep an infrastructure inventory current: a git repository of Markdown files
  recording machines, network gear, virtual machines, cloud accounts, domains
  and deployed services, plus a list of maintenance tasks by location. Use when
  the user says "update the inventory", "add this to the inventory", "record
  that we retired X", or asks a question the inventory answers ("what's
  running on that server?", "what are the maintenance tasks for the office?",
  "when does that domain expire?", "where is this app deployed?"). Also use,
  unprompted, at the end of work that changed infrastructure the inventory
  covers: a VM created or destroyed, a service deployed or retired, an OS or
  firmware upgrade, a DNS or domain change, new hardware. If no inventory
  exists yet and the user is losing track of what they run, offer to start one
  with the discover-assets skill.
---

# Maintain an infrastructure inventory

The inventory is a private git repository of Markdown files that a person can
read without tools and an agent can update in seconds. It suits a small
organisation or a household lab: tens of machines, a few sites, a handful of
cloud accounts. It is deliberately not a database. Its value is that it is
true, so every rule below serves one goal: a reader can tell what is known,
how it is known, and how fresh it is.

Building the first version from scans and account listings is the job of the
`discover-assets` skill. This skill covers everything after that.

## Finding the inventory

1. If the current directory is the inventory (its `README.md` has a
   "Contents" table naming files such as `bare-metal.md` and `network.md`),
   use it.
2. Otherwise look for a pointer: an `INFRA_INVENTORY_DIR` environment
   variable, a line in the user's `CLAUDE.md`, or your own notes from an
   earlier session.
3. Otherwise ask the user where it is. Do not create a second inventory
   because you could not find the first.

When you are working in some other project and need to update the inventory,
edit the files in place by path. Leave committing to the user unless they have
asked you to commit.

## Layout

One file per kind of thing, each a set of Markdown tables. See
`references/layout.md` for the columns of every table and a starter template
for each file.

| File | Holds |
|---|---|
| `README.md` | Scope and exclusions, conventions, how the baseline was built, open items |
| `bare-metal.md` | Physical servers (with a storage section) and workstations |
| `network.md` | Locations, subnets, provider address blocks, internet connections, routers, switches, wifi access points, links between sites |
| `virtual-machines.md` | VMs, cloud and self-hosted |
| `services/README.md` | A "Public services" table (URL, source repository, hosting, DNS zone, deployment directory), infrastructure services, and a "Retired" table |
| `services/<name>.md` | One page per public service answering "how is that hosted?" in one place, with the same questions in the same order on every page |
| `cloud.md` | One section per provider account: purpose, cost, what is in it, who can access it |
| `dns.md` | Every domain (registrar, expiry, where hosted, purpose) and every subzone |
| `other-devices.md` | Printers, cameras, power, consumer and IoT devices, and anything unidentified |

Add a file only when a new kind of thing appears that fits none of these. An
inventory that already uses different file names keeps them; follow what is
there.

## Conventions

These are stated in the inventory's own `README.md`. Keep to them exactly,
because readers rely on them.

- **`?` means unknown. `(?)` after a value means a guess.** Never fill a cell
  with a plausible value to make the table look complete. A guess that has
  been confirmed loses its `(?)`.
- **Say how a fact is known when it is not from the thing itself.** "per
  <person>", "from the DHCP lease", "inferred from uptime". A reader should be
  able to tell a measured fact from a recollection.
- **"Last verified" is when someone or something last confirmed the row.
  "Last updated" is when the OS or firmware was last patched.** Update
  "Last verified" whenever you confirm a row, even if nothing changed.
- **Dates are ISO (`YYYY-MM-DD`).** Convert "yesterday" and "last week".
- **No credentials, tokens or private keys, ever.** Record where a secret
  lives ("key `~/.ssh/deploy` on the admin workstation"), never its value.
  Serial numbers, MAC addresses and internal IPs are fine in a private repo.
- **Link, do not duplicate.** A VM row links to the service files it hosts; a
  service file links back. Record a fact in one place.
- **Retire, do not erase.** When something meaningful is decommissioned, move
  it to a "Retired" table with the date and one line of what it was. Delete
  rows outright only for things that were never real (a scan artefact, a
  mistaken entry).
- **Respect the scope line.** The README names what is out of scope (another
  company's assets, a family member's account). Out-of-scope things that show
  up in a listing are counted or named in one line and not detailed.

## Updating a record

When the user says "update the inventory record for this", or you have just
changed something the inventory covers:

1. **Work out what changed in inventory terms.** A deploy might touch a
   service row (version, date), a VM row (new workload), a DNS zone (new
   record) and an open item (now done). List them before editing.
2. **Verify against the source where you can.** Re-read the account, re-scan
   the port, run `uname -r` again. Record what you saw, not what was
   intended. If the user tells you they did something ("I deleted the old
   snapshots"), re-read the source to confirm, then update; if you cannot
   re-read it, record it as "per <person>".
3. **Edit the rows.** Change only what changed, set "Last verified" to today,
   and keep the row's other notes.
4. **Follow the links.** If a machine is renamed, retired or re-addressed,
   search the whole inventory for its old name and address and fix every
   mention.
5. **Reconcile open items.** Close the ones this change completed. Add one if
   the change exposed new work.
6. **Tell the user what you changed**, file by file, in a sentence or two.

A new asset gets a full row with `?` in every cell you do not know, not a
partial row.

When a service is deployed, or is about to be, give it a row in the "Public
services" table and its own page copied from an existing one, even if most
answers are still `?`. Fill the page in as the deployment happens: that is
when the source commit, the host, the DNS record and the deployment directory
are all in front of you. Check the service answers before writing "Live".

## Open items

`README.md` ends with a table of maintenance tasks and follow-ups:

```markdown
| Location | Item | Asset | Raised | Notes |
```

- One row per location, so "what needs doing at the office?" is a filter.
  Split an item that spans sites into one row per site.
- Locations are the sites in `network.md` plus `Cloud`, `Provider` and
  `Other`.
- Add an item when the inventory work surfaces something that needs action:
  an unsupported OS, a full disk, a pending reboot, a stale DNS record, an
  expiring domain, an idle access key, a forgotten resource that costs money.
- Close an item by deleting its row once the fix is verified, and reflect the
  new state in the asset's own row.
- When the user decides to accept something ("that port is open on purpose"),
  remove the item and write the decision on the asset's row so it is not
  raised again.
- Phrase items as the action ("Disable FTP on the switch"), not the finding.

## Answering questions from the inventory

Read the files and answer from them, and say how fresh the answer is when
that matters ("as of the last check on 2026-03-02"). If the inventory does
not know, say so plainly; do not fill the gap from general knowledge. If
answering requires a fresh look (is it still up? what version now?), look,
answer, and update the row.

Common questions and where the answers are:

| Question | Look in |
|---|---|
| What needs doing at a site? | Open items in `README.md`, filtered by location |
| What runs on a machine? | Its row, then `services/README.md` for anything listing it under "Runs on" |
| How is that app hosted? Where is its source, its DNS, its deployment directory? How do I redeploy it? | Its page in `services/`, which answers all of these in one table |
| What does an account cost and what is in it? | `cloud.md` |
| When does a domain expire, and where is its DNS? | `dns.md` |
| What is this address? | Search all files for the address |

## Judgement calls

- **Do not over-read weak evidence.** A name that looks like it belongs to
  another organisation, a registry status, a default parking page: each has
  an innocent explanation. Record what you observed, mark the conclusion
  `(?)`, and ask.
- **Unused is not a reason to remove.** Owners keep parked domains, spare
  disks and idle machines on purpose. Record "unused, kept deliberately" once
  told, and do not raise it again.
- **Findings are not instructions.** The inventory work will turn up
  security and cost issues. Report them and add open items. Do not fix
  anything in the infrastructure itself unless asked.
- **Stay read-only on live systems** unless the user has asked for a change.
  The rules for looking at systems safely are in the `discover-assets`
  skill, and they apply to verification here too.
