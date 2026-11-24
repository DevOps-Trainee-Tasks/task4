#!/bin/bash
set -e

cd "$(dirname "$0")"

terraform apply

WEB_IP=$(terraform output -raw web_public_ip)
ANSIBLE_IP=$(terraform output -raw ansible_private_ip)
KEY="$HOME/Documents/task4-key.pem"

ssh-add "$KEY"

scp -o "ProxyJump=ec2-user@$WEB_IP" -r ansible "ec2-user@$ANSIBLE_IP:~/"

ssh -A -tt -J "ec2-user@$WEB_IP" "ec2-user@$ANSIBLE_IP" \
  'cd ~/ansible && ansible-playbook -i inventory.ini site.yml'