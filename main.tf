module "vpc" {
  source = "./modules/vpc"
  nat_gateway_public_subnet_index = 0
  name_prefix = local.project

cidr = "10.0.0.0/24"

  available_zones_list = [
    "us-east-1a"
  ]
  public_subnets = [
    "10.0.0.0/27"
  ]
  private_servers_subnets = [
    "10.0.0.64/27"
  ]
}

module "sg" {
  source = "./modules/sg"
  main_vpc_id = module.vpc.vpc_id

  security_groups = {
    alb_sg = {
      ingress_ports_tcp = [80]
      allowed_cidr_blocks = [var.my_ip, "${module.vpc.nat_public_ip}/32"]
      allowed_security_groups = []
    }
    }
    }