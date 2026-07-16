#!/bin/bash
exec > /tmp/gophish-fix.txt 2>&1
echo "== refresh kali-archive-keyring =="
echo kali | sudo -S wget -q https://archive.kali.org/archive-keyring.gpg -O /usr/share/keyrings/kali-archive-keyring.gpg && echo "keyring downloaded OK" || echo "keyring download FAILED"
echo "== apt-get update (post-keyring) =="
echo kali | sudo -S apt-get update -y 2>&1 | tail -20
echo "== apt-get install gophish =="
echo kali | sudo -S DEBIAN_FRONTEND=noninteractive apt-get install -y gophish 2>&1 | tail -30
echo "== verify =="
which gophish 2>&1
dpkg -l 2>/dev/null | grep -i gophish
echo "-- /etc/gophish --"; ls -la /etc/gophish/ 2>&1
echo "-- listen_url lines --"; grep -in listen_url /etc/gophish/config.json 2>&1
echo "DONE"
