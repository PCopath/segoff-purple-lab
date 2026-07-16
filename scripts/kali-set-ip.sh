#!/bin/bash
exec > /tmp/setip.txt 2>&1
CON="Wired connection 1"
echo "== setting static 192.168.4.155 =="
echo kali | sudo -S nmcli con mod "$CON" ipv4.addresses 192.168.4.155/24 ipv4.gateway 192.168.4.2 ipv4.dns "192.168.4.2 8.8.8.8" ipv4.method manual 2>&1
echo kali | sudo -S nmcli con up "$CON" 2>&1
sleep 3
echo "== new ip =="; ip -4 addr show eth0 | grep inet
echo -n "== ping .152 (Elastic): "; ping -c1 -W2 192.168.4.152 >/dev/null 2>&1 && echo OK || echo FAIL
echo -n "== internet (1.1.1.1): "; ping -c1 -W2 1.1.1.1 >/dev/null 2>&1 && echo OK || echo FAIL
echo -n "== dns (deb.debian.org): "; getent hosts deb.debian.org >/dev/null 2>&1 && echo OK || echo FAIL
