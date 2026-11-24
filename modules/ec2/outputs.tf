output "public_ip" {
  value = aws_instance.instances["public"].public_ip
}

output "private_ip" {
  value = aws_instance.instances["ansible"].private_ip
}