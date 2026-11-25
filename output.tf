output "ansible_private_ip" {
  value = module.ansible_ec2.private_ip
}