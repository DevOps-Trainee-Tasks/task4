#!/bin/bash
set -e

cd "$(dirname "$0")"

WEB_IP=$(terraform output -raw web_public_ip)
ANSIBLE_IP=$(terraform output -raw ansible_private_ip)
KEY="$HOME/Documents/task4-key.pem"

ssh-add "$KEY"

ssh -J "ec2-user@$WEB_IP" "ec2-user@$ANSIBLE_IP" \
  'command -v rsync >/dev/null || sudo dnf install -y rsync'

rsync -az --exclude='.DS_Store' -e "ssh -J ec2-user@$WEB_IP" \
  ansible/ "ec2-user@$ANSIBLE_IP:~/ansible/"

ssh -A -tt -J "ec2-user@$WEB_IP" "ec2-user@$ANSIBLE_IP" \
  'cd ~/ansible && ansible-playbook -i inventory.ini site.yml'