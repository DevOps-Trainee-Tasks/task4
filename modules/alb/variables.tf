variable "name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "vpc_id" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "web_security_group_id" {
  type = string
}

variable "instance_id" {
  type = string
}

variable "certificate_arn" {
  type = string
}