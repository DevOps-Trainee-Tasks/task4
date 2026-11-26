module "vpc" {
  source = "./modules/vpc"
  nat_gateway_public_subnet_index = 0
  name_prefix = local.project

cidr = "10.0.0.0/24"

  available_zones_list = [
    "us-east-1a",
    "us-east-1b"
  ]
  public_subnets = [
    "10.0.0.0/27",
    "10.0.0.32/27"
  ]
  private_servers_subnets = [
    "10.0.0.64/27"
  ]
}

module "sg" {
  source = "./modules/sg"
  main_vpc_id = module.vpc.vpc_id

  security_groups = {
    ansible_sg = {
      ingress_ports_tcp = [22]
      allowed_cidr_blocks = []
      allowed_security_groups = ["public_sg"]
    }
    public_sg = {
      ingress_ports_tcp = [22]
      allowed_cidr_blocks = ["0.0.0.0/0"]
      allowed_security_groups = ["ansible_sg"]
    }

    alb_sg = {
      ingress_ports_tcp = [80, 443]
      allowed_cidr_blocks = ["0.0.0.0/0"]
      allowed_security_groups = []
    }
  }
}

module "ansible_ec2" {
  source = "./modules/ec2"

  ami = local.ansible_ami
  instance_type = local.instance_type
  subnet_id = module.vpc.private_servers_subnet_ids[0]
  security_group_id = module.sg.security_group_ids["ansible_sg"]
  key_name = var.ec2_key_pair_name
  name = "${local.project}-ansible"
  iam_instance_profile = "task4-ansible-secrets"
}

module "public_ec2" {
  source = "./modules/ec2"
  depends_on = [module.vpc]

  ami = local.public_ami
  instance_type = local.instance_type
  subnet_id = module.vpc.public_subnet_ids[0]
  security_group_id = module.sg.security_group_ids["public_sg"]
  key_name = var.ec2_key_pair_name
  name = "${local.project}-public"
  private_ip = "10.0.0.10"
}

module "alb" {
  source = "./modules/alb"

  name = "${local.project}-alb"
  subnet_ids = module.vpc.public_subnet_ids
  vpc_id = module.vpc.vpc_id
  security_group_id = module.sg.security_group_ids["alb_sg"]
  web_security_group_id = module.sg.security_group_ids["public_sg"]
  instance_id = module.public_ec2.instance_id
  certificate_arn = local.acm_certificate_arn
}
