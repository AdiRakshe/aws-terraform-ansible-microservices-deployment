data "aws_caller_identity" "current" {}

# create s3 bucket
resource "aws_s3_bucket" "s3_bucket" {
  bucket = "posts-assignment2"
  force_destroy = true
}

