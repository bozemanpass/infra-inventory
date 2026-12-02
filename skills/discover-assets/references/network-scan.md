# Scanning local networks and reading network devices

Commands that work without root. Replace the example ranges with the user's.
Keep raw scan output in a scratch directory, not in the inventory repo.

## Find the subnets and the path between sites

```
ip -4 -br addr                 # this machine's addresses
ip route                       # default gateway
traceroute -n <address at another site>
```

Each traceroute hop is a routing device to inventory. Hops that answer
traceroute often do not answer a ping sweep; that is normal.

### Running inside WSL2

WSL2 sits behind NAT on the Windows host, so it has no view of the LAN's ARP
table and broadcast discovery does not cross. Unicast scanning works. Use the
Windows tools for the rest:

```
arp.exe -a                     # the LAN ARP table (run again after a sweep)
tracert.exe -d <address>       # if traceroute is not installed
powershell.exe -NoProfile -Command "Get-DnsClientServerAddress -AddressFamily IPv4"
```

## Host discovery

```
nmap -sn -PE -PS22,80,443,3389,445 -PA80 -T4 <subnet> [<subnet> ...] -oG discovery.gnmap
```

Run the ARP listing afterwards; the sweep populates it. The ARP table also
shows devices that ignore pings.

## Service scan of the live hosts

```
nmap -Pn -sT -sV --version-light -T4 --top-ports 200 \
  -p T:21,22,23,25,53,80,139,443,445,515,631,2049,3306,3389,5060,5432,5900,6443,8080,8443,9100 \
  --script "http-title,ssh-hostkey,smb-os-discovery,ssl-cert,rdp-ntlm-info,http-server-header" \
  --host-timeout 4m -iL live.txt -oN services.txt -oX services.xml
```

Run it in the background; it takes minutes. Add ports the user's gear is
known to use (vendor management ports, non-default SSH ports). If a server
shows no SSH port, ask: it is often on a non-default port.

For a fragile embedded device, ping it and check a few ports only:

```
nmap -Pn -sT -T3 -p 23,80,443,502 <address>
```

## Turning results into identities

- **MAC vendor:** look up the first three bytes in
  `/usr/share/nmap/nmap-mac-prefixes`. A locally-administered address (second
  hex digit 2, 6, A or E) is a randomised MAC, usually a phone or tablet.
- **Reverse DNS** against the LAN's resolver: `dig +short -x <ip> @<router>`.
- **TLS certificate subject:** printers and appliances put their host name or
  serial in it; a BMC says "IPMI".
- **SSH banner:** the OpenSSH package version pins the distro release.
- **RDP and SMB:** give the Windows computer name and build number.
- **HTTP title or Server header:** names the product on most appliances.
- **One MAC with several addresses:** a host that has moved between leases, or
  wired plus wifi on one machine. Check DHCP before assuming a VM host.

A BMC or IPMI interface belongs to a server; pair them from DHCP comments or
adjacent addresses, and mark the pairing `(?)` until confirmed.

## Reading routers and switches

If the user manages devices through a GUI, give them these and ask for the
output pasted back.

### MikroTik RouterOS

```
/system identity print
/system resource print
/system routerboard print
/ip address print
/ip neighbor print detail without-paging
/ip dhcp-server lease print detail without-paging
/interface ethernet print
/ip service print
```

- Add `file=<name>` to any `print` to save it on the device.
- `routerboard print` gives model, serial, and current versus available
  boot firmware; a mismatch means the firmware was not upgraded with the OS.
- A virtual router (CHR) has no `routerboard` menu.
- In `/ip service print`, entries flagged dynamic are listeners opened by
  internal processes (routing, neighbour discovery), not management services
  that can be disabled there.
- In leases, `status=bound` is active. `last-seen` on a `waiting` static
  lease shows how stale a reservation is.

### Cisco IOS and similar

```
show version
show inventory
show ip interface brief
show lldp neighbors detail
show cdp neighbors detail
show ip dhcp binding
show interfaces status
```

### OpenWrt and other Linux-based routers

```
ubus call system board
cat /tmp/dhcp.leases
ip -4 -br addr
ip neigh
```

### Anything else

Ask for the equivalents: device identity and model, OS and firmware version,
interface addresses, active DHCP leases, and the LLDP or neighbour table. A
status page copied from a web UI is enough.

## After the owner changes something

When the user says they have closed a port or upgraded a device, re-scan that
host's management ports and re-read its version before updating the row:

```
nmap -Pn -sT -T4 -p 21,22,23,80,443,<vendor ports> <address>
```

A device that stops answering right after an upgrade is usually rebooting.
