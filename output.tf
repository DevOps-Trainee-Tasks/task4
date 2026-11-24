output "web_public_ip" {
  value = module.web_eip.public_ip
}

output "ansible_private_ip" {
  value = module.ansible_ec2.private_ip
}