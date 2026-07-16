#!/bin/bash
exec > /tmp/diag.txt 2>&1
echo "== whoami =="; id
echo "== hostname =="; hostname
echo "== ip -4 =="; ip -4 addr show
echo "== default route =="; ip route | grep default
echo "== active connections =="; nmcli -t -f NAME,DEVICE,STATE connection show --active
echo "== all connections =="; nmcli -t -f NAME,UUID,TYPE,DEVICE connection show
echo -n "== ping .152 (Elastic): "; ping -c1 -W2 192.168.4.152 >/dev/null 2>&1 && echo OK || echo FAIL
echo -n "== ping .153 (Windows): "; ping -c1 -W2 192.168.4.153 >/dev/null 2>&1 && echo OK || echo FAIL
echo -n "== internet (1.1.1.1): "; ping -c1 -W2 1.1.1.1 >/dev/null 2>&1 && echo OK || echo FAIL
echo "== msfconsole present =="; which msfconsole msfvenom 2>&1
echo "== gophish present =="; which gophish 2>&1; dpkg -l | grep -i gophish 2>&1
