#!/bin/sh
# Read-only fact collection for one Linux host. No sudo, no writes.
# Usage:  ssh [-p PORT] user@host 'sh -s' < facts.sh
# Works without root; lines whose command is missing or forbidden come back empty.

echo "host=$(hostname -f 2>/dev/null || hostname)"
[ -r /etc/os-release ] && . /etc/os-release
echo "os=$PRETTY_NAME"
echo "kernel=$(uname -r)"
echo "cpu=$(lscpu 2>/dev/null | sed -n 's/^Model name: *//p' | head -1)"
echo "sockets=$(lscpu 2>/dev/null | sed -n 's/^Socket(s): *//p') threads=$(nproc 2>/dev/null)"
echo "mem=$(free -h 2>/dev/null | awk '/^Mem/{print $2}')"
echo "vendor=$(cat /sys/class/dmi/id/sys_vendor 2>/dev/null)"
echo "product=$(cat /sys/class/dmi/id/product_name 2>/dev/null)"
echo "board=$(cat /sys/class/dmi/id/board_vendor 2>/dev/null) $(cat /sys/class/dmi/id/board_name 2>/dev/null)"
echo "virt=$(systemd-detect-virt 2>/dev/null)"

echo "--block devices"
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,MODEL 2>/dev/null | grep -v '^loop'
echo "--raid"
grep -E '^md|blocks' /proc/mdstat 2>/dev/null | head -8
command -v zpool >/dev/null 2>&1 && zpool list -H 2>/dev/null | head -5
echo "--filesystems"
df -h -x tmpfs -x devtmpfs -x overlay -x squashfs -x efivarfs 2>/dev/null

echo "--addresses"
ip -4 -br addr 2>/dev/null | grep -v '^lo'

echo "boot=$(uptime -s 2>/dev/null)"
echo "last_upgrade=$( (zgrep -h ' upgrade ' /var/log/dpkg.log /var/log/dpkg.log.1 2>/dev/null | tail -1 | cut -c1-19) ; (rpm -qa --last 2>/dev/null | head -1 | awk '{print $2,$3,$4,$5}') )"
echo "reboot_required=$([ -f /var/run/reboot-required ] && echo yes || echo no)"

echo "--listening tcp"
ss -tlnH 2>/dev/null | awk '{print $4}' | sort -u | tr '\n' ' '; echo

echo "--virtual machines"
virsh -c qemu:///system list --all 2>/dev/null | sed 1,2d | head -20
echo "--containers"
docker ps --format '{{.Names}} | {{.Image}}' 2>/dev/null | head -30
echo "--kubernetes"
command -v k3s >/dev/null 2>&1 && k3s --version 2>/dev/null | head -1
kubectl get nodes -o wide 2>/dev/null | head -5

echo "--running services (trimmed)"
systemctl list-units --type=service --state=running --no-legend 2>/dev/null \
  | awk '{print $1}' \
  | grep -vE '^(systemd|dbus|getty|user@|cron|rsyslog|polkit|ssh|snapd|udisks|unattended|multipathd|ModemManager|networkd|irqbalance|accounts|thermald|fwupd|upower|packagekit|serial-getty|chrony|atd)' \
  | tr '\n' ' '; echo
