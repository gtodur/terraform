# ROOT MODULE: the folder you run terraform in. It configures the provider once;
# child modules inherit it. It calls children with `module` blocks and wires them together.
provider "aws" {
  region  = var.region
  profile = var.profile
}

locals {
  name = "tf-modules"
  tags = {
    Project = "terraform-learning"
    Owner   = "guru"
  }
}

# for_each = one bucket PER environment. Instances are addressed aws_s3_bucket.data["dev"], ["staging"].
resource "aws_s3_bucket" "data" {
  for_each = var.environments

  bucket_prefix = "${local.name}-${each.key}-"
  force_destroy = true
  tags          = local.tags
}

# for_each on a module block: a full copy of the module per map key (module.network["dev"], ...).
module "network" {
  source   = "./modules/network" # local path; registry modules use source + version instead
  for_each = var.environments

  # inputs: left side is the module's variable, right side is any expression from the root
  name_prefix = "${local.name}-${each.key}"
  tags        = merge(local.tags, { Environment = each.key })
}

module "compute" {
  source   = "./modules/compute"
  for_each = var.environments

  name_prefix   = "${local.name}-${each.key}"
  tags          = merge(local.tags, { Environment = each.key })
  instance_type = each.value.instance_type
  bucket_arn    = aws_s3_bucket.data[each.key].arn

  # Pick the SAME environment's network. [each.key] looks up the matching copy.
  security_group_id = module.network[each.key].security_group_id
}
