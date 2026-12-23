# LOCALS: named expressions computed once and reused. Not inputs, callers can't set them.
locals {
  file_path = "${path.module}/out/${var.env}-greeting.txt" # path.module = this folder
}

# DATA: a READ-ONLY lookup of something that already exists. Terraform never creates or deletes it.
data "local_file" "motto" {
  filename = "${path.module}/motto.txt"
}

# RESOURCE: something Terraform OWNS. "local_file" is the type, "greeting" is our local name.
# Address = local_file.greeting. Other blocks reference its attributes the same way.
resource "local_file" "greeting" {
  filename = local.file_path
  content  = "Hello, ${var.name}!\nMotto: ${data.local_file.motto.content}"
}

# terraform_data is built into Terraform (no provider needed). We use it as a stand-in for a real
# AWS resource so we can see BOTH kinds of change in a plan:
#   input            -> changing it is an in-place UPDATE   (~), like editing a tag
#   triggers_replace -> changing it forces DESTROY+CREATE   (-/+), like changing an EC2 AMI
resource "terraform_data" "release" {
  input            = { version = var.app_version }
  triggers_replace = [var.env]
}

# State demo: a value we pretend is a secret. `sensitive` hides it on screen only.
resource "terraform_data" "secret_demo" {
  input = var.demo_secret
}
