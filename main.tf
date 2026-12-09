terraform {
  backend "s3" {
    bucket = "terraform-state-backend-bucket-vijaya-bhaskar-gagla"
    key    = "terraform.tfstate"
    region = "us-east-1"
    /*
    With Terraform version 1.10 or later., 
    you do not need a DynamoDB table to lock Terraform state in an S3 bucket.
    */
    use_lockfile = true
  }

}
module "compute" {
  source = "./modules/compute"
  #Meta-Arguments : Count and for_each
  #count = var.instance_count
  for_each = {
    dev  = "t3.micro"
    test = "t3.small"
    prod = "t3.medium"
  }

  instance_type = each.value
  Name          = each.key
  Environment   = var.Environment

}




