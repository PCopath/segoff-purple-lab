#!/bin/bash
exec > /tmp/gophish-setup.txt 2>&1
echo "== service unit (key lines) =="
echo kali | sudo -S systemctl cat gophish 2>/dev/null | grep -E "ExecStart|WorkingDirectory|User="
echo "== backup + set admin listen_url to 0.0.0.0:3333 =="
echo kali | sudo -S cp -n /etc/gophish/config.json /etc/gophish/config.json.bak
echo kali | sudo -S sed -i 's/"listen_url": "127.0.0.1:3333"/"listen_url": "0.0.0.0:3333"/' /etc/gophish/config.json
echo "-- admin_server block --"
echo kali | sudo -S sed -n '1,12p' /etc/gophish/config.json
echo "== enable + start service =="
echo kali | sudo -S systemctl enable --now gophish 2>&1
sleep 5
echo "== is-active =="; echo kali | sudo -S systemctl is-active gophish
echo "== admin password (from journal, first run) =="
echo kali | sudo -S journalctl -u gophish --no-pager 2>/dev/null | grep -iE "please login|password" | tail -5
echo "== listening ports =="
echo kali | sudo -S ss -tlnp 2>/dev/null | grep -E ":3333|:80 "
echo "DONE"
