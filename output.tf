output "ansible_private_ip" {
  value = module.ansible_ec2.private_ip
}

output "web_public_ip" {
  value = module.public_ec2.public_ip
}