terraform {
  backend "s3" {
    bucket       = "eks-terraform-state-waifeb2"
    key          = "eks/terraform.tfstate"
    region       = "eu-west-1"
    use_lockfile = true
    encrypt      = true
  }
}