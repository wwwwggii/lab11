#!/bin/bash
# basic node setup: hostname + /etc/hosts + sshd
PW=123456
M=10.233.90.247
S1=10.233.90.168
S2=10.233.90.138
name=$1
[ -z "$name" ] && name=$(hostname)
echo "$PW" | sudo -S -p '' hostname "$name"
printf "%s master\n%s slave1\n%s slave2\n" "$M" "$S1" "$S2" > /tmp/hosts.add
grep -q "slave1" /etc/hosts || echo "$PW" | sudo -S -p '' sh -c 'cat /tmp/hosts.add >> /etc/hosts'
if [ ! -f /usr/sbin/sshd ]; then
  echo "$PW" | sudo -S -p '' apt-get update
  echo "$PW" | sudo -S -p '' apt-get install -y openssh-server
fi
echo "$PW" | sudo -S -p '' service ssh restart
echo "=== node setup done ==="
hostname
tail -4 /etc/hosts
service ssh status | head -3
