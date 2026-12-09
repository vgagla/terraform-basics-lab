resource "aws_s3_bucket" "my_bucket" {
  bucket = "my-vijaya-bhaskar-gagla-12345"

  tags = {
    Name        = "MyBucket"
  }

  #Meta-Arguments : lifecycle - prevent_destroy is true, so that the S3 is not destroyed when the terraform destroy command is run.
  #This is useful for preserving data in S3 buckets or databases
  lifecycle {
    prevent_destroy = true
  }

  
}