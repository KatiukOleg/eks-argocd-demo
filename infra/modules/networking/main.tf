data "aws_availability_zones" "available" {
    state = "available"

    filter {
        name = "opt-in-status"
        values = ["opt-in-not-required"]
    }
}

locals {
  azs = slice(sort(data.aws_availability_zones.available.names), 0, var.az_count)
}

module "vpc" {
    source = "terraform-aws-modules/vpc/aws"
    version = "6.6.0"

    name = var.name
    cidr = var.vpc_cidr
    azs = local.azs

    private_subnets = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, 0 + i)]
    public_subnets = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, 10 + i)]

    enable_dns_support = true
    enable_dns_hostnames = true
    enable_nat_gateway = true
    single_nat_gateway = var.single_nat_gateway
    one_nat_gateway_per_az = !var.single_nat_gateway
    map_public_ip_on_launch = false

    private_subnet_tags = { "kubernetes.io/role/internal-elb" = "1" }
    public_subnet_tags = { "kubernetes.io/role/elb" = "1" }

    enable_flow_log = true
    create_flow_log_cloudwatch_iam_role = true
    create_flow_log_cloudwatch_log_group = true
    flow_log_cloudwatch_log_group_retention_in_days = 2

}