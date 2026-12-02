---
name: discover-assets
description: >-
  Find out what infrastructure someone actually has and write it into an
  inventory: scan local networks, read DHCP leases and router neighbour
  tables, collect hardware and OS facts from servers, list cloud accounts
  (droplets, instances, buckets, DNS zones, costs), trace what CI jobs create,
  and reconcile domain registrations. Use when the user wants to build an
  inventory from scratch, says they have lost track of what they run or
  deployed ("I found machines I didn't know I had", "what's in this cloud
  account?", "what are we paying for?", "which domains do we own?"), asks to
  re-scan and compare against the existing inventory, or wants one area
  audited (a subnet, an account, a registrar). Everything here is read-only.
---

# Discover assets for an infrastructure inventory

This skill is the fact-finding half of the inventory: it looks at networks,
machines and accounts and turns what it sees into rows. Where the rows go and
how they are written is defined by the `maintain-inventory` skill (read its
`references/layout.md` for the file templates). Use this skill to build the
first baseline, to audit one area, or to re-scan and report what changed.

The user is the best source. Scans find addresses and open ports; they do not
find names, purposes, owners or history. Expect a conversation: you find
something, the user says what it is, you record both. Write each fact down as
soon as you have it instead of saving it up.

## Ground rules

These apply to every step.

1. **Read-only.** No `sudo`, no writes, no configuration changes, no
   restarts. If a fact needs root, ask first or ask the user to run it.
2. **Get a go-ahead before active scanning,** and say which ranges you will
   scan. Only scan networks and hosts the user says are theirs.
3. **Stay inside the scope.** Ask early what is out of scope (another
   company's systems, a family member's account) and write it at the top of
   the README. If out-of-scope things appear in a listing, count them or name
   them in one line and move on. A name that looks out of scope is a prompt to
   ask, not proof.
4. **Credentials never go in the conversation or the repo.** Ask the user to
   put a token in a file only they can read (`chmod 600`), and load it per
   command without echoing it. Ask for the narrowest read-only credential the
   provider offers. If a credential turns out to allow writes, say so and
   still only read. Remind the user at the end to revoke what was created for
   the exercise.
5. **Be gentle with small devices.** Embedded gear (charge controllers,
   cameras, old switches) gets a ping and a handful of ports, not a full
   version scan.
6. **Do not connect to addresses that may belong to strangers.** A DNS record
   pointing at a released cloud address may now be someone else's server.
   Look up reverse DNS and ownership; do not probe it.
7. **Record evidence, hedge conclusions.** Write what you observed. Mark
   anything inferred with `(?)` and say what it was inferred from. When the
   user corrects you, fix every place the wrong idea was written.
8. **Report findings; do not fix them.** Discovery turns up exposed ports,
   unsupported systems, idle keys and wasted spend. Add them to the open
   items and tell the user. Change nothing.

## Order of work

Create the inventory skeleton first (README with scope and conventions, empty
tables), then work through the sources below, writing rows as you go. A
sensible order, cheapest and broadest first:

1. What the workstation already knows
2. Local networks
3. Routers and switches
4. Servers
5. Cloud accounts
6. CI and automation
7. Domains and DNS
8. Reconcile, then list what is still unknown

Skip what does not apply. After each source, tell the user what was found,
what it could not tell you, and what you need from them next.

## 1. What the workstation already knows

Before scanning anything, read what is on the machine you are running on:

- SSH client config and `known_hosts` (host names, ports, jump hosts; hashed
  entries give a count only).
- Kubernetes contexts, cloud CLI profiles, and config files for deployment
  tools (read names and endpoints; do not print secrets).
- Deployment directories and specs in the user's projects: they name the
  host, the URL and the image for each deployed app.
- Your own notes from earlier sessions.

This usually yields the services section and the names of the important
servers before any packet is sent. For each deployed app, start its page in
`services/` straight away (source repository, host, URL, DNS zone, deployment
directory), and note any deployment directory that exists only on this one
machine.

## 2. Local networks

See `references/network-scan.md` for commands. In outline:

- Find the subnets: the machine's own, and any the user names (other sites,
  public blocks, transit links). A traceroute to another site reveals the
  hops in between.
- Host discovery (ping sweep) on each, then a modest service scan of the
  hosts that answered.
- Join the results with the ARP table to get MAC addresses, and look up each
  MAC's vendor. The vendor alone identifies most printers, cameras, smart
  plugs and network gear.
- Reverse-resolve every address against the local DNS server.
- TLS certificate subjects, SSH banners, SMB and RDP names, and web page
  titles give host names and models for free.

Sort what you find: servers and workstations to `bare-metal.md`, network gear
to `network.md`, everything else to `other-devices.md`, with an
"Unidentified" table for what you cannot name. Listing the consumer devices is
worth it, because the next scan can then tell a new device from a known one.
Phones and watches with randomised MACs are summarised in a line, not tracked.

## 3. Routers and switches

The router knows more than any scan. Ask for, or collect if you have access:

- **Active DHCP leases:** host names, MACs, static reservations, and the
  owner's own comments. Use bound leases only; stale reservations are a
  cleanup item, not inventory.
- **Neighbour discovery tables** (LLDP, CDP, vendor protocols): identity,
  model and OS version of every adjacent network device. Walking these hop by
  hop maps a chain of devices no scan can see into.
- **Identity, model, serial, OS and firmware versions, addresses per
  interface,** and on a managed switch the port list with its labels.

Many people manage network gear through a GUI and have no SSH keys on it. Then
give the user the exact commands and ask them to paste the output; merge each
paste as it arrives. `references/network-scan.md` has the command sets for
common platforms.

Uptime gives an approximate "last updated" date for devices that reboot only
to upgrade; mark it `(?)`.

## 4. Servers

For each Linux host you can log into, run `scripts/facts.sh` over SSH:

```
ssh [-p PORT] user@host 'sh -s' < scripts/facts.sh
```

It collects, without root: OS and kernel, CPU, memory, board, every disk with
its filesystem and mount point, addresses, boot time, last package upgrade,
whether a reboot is pending, listening ports, VMs, containers, and running
services. From that, write the server row and a storage table. Note
unmounted disks and anything nearly full.

- If key login is refused, stop and ask. Do not try other keys, users or
  ports beyond what the user suggests.
- Hardware-token keys need the user present; batch the work into one
  connection.
- For hosts you cannot reach, offer the script for the user to run and paste.
- A machine that is a VM host gets its guests listed in
  `virtual-machines.md`; a jump host to out-of-scope systems is not a path
  you take.
- If the server runs a monitoring system, its configuration is an inventory
  source in its own right: what is checked, and who is alerted.

Ask the user for each server's role in a few words. What is running is
evidence of the role, not the role.

## 5. Cloud accounts

See `references/cloud-and-dns.md` for per-provider calls. For every account:

- **Identity and purpose:** which login, what it is for. Organisations often
  have several accounts per provider, and forget one.
- **Everything that exists, in every region:** compute, managed databases,
  clusters, functions, volumes, snapshots, images, buckets, registries, load
  balancers, reserved addresses, firewalls, DNS zones. Record the zeroes too.
- **Cost:** the last three invoices and what the lines are. The bill is the
  fastest way to find a forgotten resource, and a resource that is switched
  off may still be billed in full.
- **Itemised invoices and audit or action logs** name resources that no
  longer exist. That is how short-lived machines created by CI become
  visible.
- **Access:** users, keys, their age and last use, MFA on the root or owner
  login.

Plain HTTPS calls are enough for providers with bearer-token APIs. Providers
that sign every request need their CLI.

Things to look for and raise as open items: resources that are off or
unattached but billed, old snapshots of machines that no longer exist,
storage with no access block, access keys unused for years, and DNS records
pointing at addresses that are no longer in the account.

## 6. CI and automation

An account can look empty and still be in constant use. Check what creates
resources on a schedule:

- Search every workflow file in the user's source-hosting organisations for
  provider tokens, CLI calls and provisioning tools. Search all repositories,
  private ones included; a local clone of some of them is not coverage.
- For each workflow that matches: its triggers and schedule, when it last
  ran and whether it passed, and the repository variables that name the
  zone, registry, bucket and project it uses.
- List the secret names and when each was last set. Values are never
  readable, and should not be.
- Match resource-name prefixes in the test code to the names on the invoices
  to confirm which job creates what.

Record this once per account under "Transient use by CI jobs" in `cloud.md`.
Workflows that mention a provider but have never run, or are stale copies in
old forks, go in a separate short table. Other provider accounts that exist
only for CI are recorded with their purpose and not listed in detail.

## 7. Domains and DNS

Registrations and DNS hosting are separate things, often at different
companies, and both drift.

- **Registrars:** get the domain list from each registrar account (an export
  or a paste is fine, and is safer than an API key where keys cannot be made
  read-only). Record expiry, auto-renew and lock.
- **Public records** (RDAP, whois) fill in registration and expiry dates and
  the name servers the registry actually delegates to.
- **Hosted zones:** from each DNS provider account, list the zones and
  summarise the records.
- **Reconcile the three:** every registered domain should have a known DNS
  home; every hosted zone should be one the registry delegates to (a zone
  nobody points at does nothing); every address a record points at should be
  something in the inventory.
- **Subzones** delegated to a different account or provider get their own
  table: parent hosted where, child hosted where.

Read registry data carefully. A reseller platform and its registrar of record
have different names. A registrar's default parking page is not a sign of
expiry. A registry's "auto-renew period" status appears both for domains that
were renewed and for domains that are lapsing. When in doubt, ask the user
what they intended.

## 8. Reconcile and hand over

- Cross-check sources against each other: an address in DNS that matches a
  host from the scan confirms both; a mismatch is a question for the user.
- Write the "Baseline" paragraph in the README: date, sources, and what was
  not covered.
- Gather everything that needs action into the open items table, one row per
  location.
- Give the user a short list of what is still `?`, most useful first.
- Remind them which credentials were created for the exercise so they can
  revoke them.

## Re-scanning later

To check an existing inventory against reality, repeat the relevant source
and compare instead of rewriting:

- **Known and unchanged:** update "Last verified".
- **Known but different** (new version, new address, more disk used): update
  the row.
- **New:** add a row, and ask the user what it is.
- **Missing:** do not delete. Ask whether it was retired, moved or is just
  switched off, then retire or annotate it.

Report the differences as a short list. That list is the point of a re-scan.
