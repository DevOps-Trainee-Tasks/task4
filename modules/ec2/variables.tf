variable "ami" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "key_name" {
  type = string
}

variable "name" {
  type = string
}

variable "private_ip" {
  type = string
  default = null
}

variable "iam_instance_profile" {
  type    = string
  default = null
}