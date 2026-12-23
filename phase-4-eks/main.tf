provider "aws" {
  region  = var.region
  profile = var.profile
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 3) # 3 AZs: the first three in the region
}

# COMMUNITY VPC MODULE: VPC, subnets, route tables, internet gateway and NAT gateway in one block.
#   private subnets: where the nodes live. No public IPs, they reach the internet only via NAT.
#   public subnets:  where internet-facing load balancers will live; route straight to the internet gateway.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0" # >= 6.0.0 and < 7.0.0

  name = var.cluster_name
  cidr = var.vpc_cidr
  azs  = local.azs

  # cidrsubnet(prefix, newbits, n) carves smaller blocks out of the VPC range:
  # big /20s for private (that's where all the pod and node IPs live), small /24s for public.
  private_subnets = [for k, az in local.azs : cidrsubnet(var.vpc_cidr, 4, k)]
  public_subnets  = [for k, az in local.azs : cidrsubnet(var.vpc_cidr, 8, k + 48)]

  # Nodes in private subnets still need to pull images and call AWS APIs, which takes a NAT gateway.
  # A NAT gateway costs ~$0.045/hour plus data. ONE shared gateway is cheapest; for production use one
  # per AZ so an AZ outage doesn't cut off all nodes.
  enable_nat_gateway = true
  single_nat_gateway = true

  # Tags that Kubernetes / the AWS load balancer controller read to decide where to put load balancers.
  public_subnet_tags  = { "kubernetes.io/role/elb" = 1 }          # internet-facing load balancers
  private_subnet_tags = { "kubernetes.io/role/internal-elb" = 1 } # internal load balancers
}

# COMMUNITY MODULE: creates the cluster, its IAM roles, security groups, OIDC provider and the node group.
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0" # >= 21.0.0 and < 22.0.0; v21 renamed inputs (name, kubernetes_version), so mind the major

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets # nodes and the control-plane network interfaces go in the PRIVATE subnets

  # The module defaults the public API endpoint to OFF. We need it on so kubectl on this machine works,
  # but only from the CIDRs we allow. It is still IAM-authenticated; the CIDR list is a second layer.
  endpoint_public_access       = true
  endpoint_public_access_cidrs = var.api_allowed_cidrs

  # Makes the identity running Terraform a cluster admin. Without it you create a cluster you can't use.
  enable_cluster_creator_admin_permissions = true

  # Lets the CI pipeline's role run `helm upgrade` against the cluster. Creating a cluster does NOT give any
  # other IAM role access to it; each one needs an EKS access entry. Scoped to ONE namespace, not cluster-wide.
  # Pass the apply role ARN from terraform/phase-5-oidc. null = no entry (the default for local-only use).
  access_entries = var.ci_deploy_role_arn == null ? {} : {
    ci_deploy = {
      principal_arn = var.ci_deploy_role_arn
      policy_associations = {
        namespace_admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSAdminPolicy"
          access_scope = { type = "namespace", namespaces = [var.app_namespace] }
        }
      }
    }
  }

  # A managed node group: AWS-managed EC2 nodes in an Auto Scaling group. The map key is its name.
  eks_managed_node_groups = {
    default = {
      instance_types = [var.node_instance_type]
      min_size       = 1
      max_size       = 3
      desired_size   = 2
    }
  }
}
