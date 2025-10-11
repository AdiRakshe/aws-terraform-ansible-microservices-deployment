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

# enable versioning
resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.s3_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# add a policy that allows load balancer logs to be stored in the bucket
resource "aws_s3_bucket_policy" "logs_policy" {
  bucket = aws_s3_bucket.s3_bucket.id

  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::127311923021:root"
      },
      "Action": "s3:PutObject",
      "Resource": [
        "arn:aws:s3:::posts-assignment2/alb/AWSLogs/${data.aws_caller_identity.current.account_id}/*",
        "arn:aws:s3:::posts-assignment2/backend-alb/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
      ]
    },
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "elasticloadbalancing.amazonaws.com"
      },
      "Action": "s3:PutObject",
      "Resource": [
        "arn:aws:s3:::posts-assignment2/alb/AWSLogs/${data.aws_caller_identity.current.account_id}/*",
        "arn:aws:s3:::posts-assignment2/backend-alb/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
      ]
    },
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "elasticloadbalancing.amazonaws.com"
      },
      "Action": "s3:GetBucketAcl",
      "Resource": "arn:aws:s3:::posts-assignment2"
    }
  ]
}
POLICY
}
