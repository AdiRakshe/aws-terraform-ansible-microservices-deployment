data "aws_caller_identity" "current" {}

# create s3 bucket
resource "aws_s3_bucket" "s3_bucket" {
  bucket = "posts-assignment2"
  force_destroy = true
}

# Enable S3 bucket ACL
resource "aws_s3_bucket_ownership_controls" "s3_bucket_acl_ownership" {
  bucket = aws_s3_bucket.s3_bucket.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# Set bucket ACL
resource "aws_s3_bucket_acl" "s3_bucket_acl" {
  depends_on = [aws_s3_bucket_ownership_controls.s3_bucket_acl_ownership]
  bucket = aws_s3_bucket.s3_bucket.id
  acl    = "private"
}

