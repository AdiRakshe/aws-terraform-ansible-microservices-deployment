#!/bin/bash

set -e # exit on any error

trap 'echo "An error occured. Exiting..."' ERR # display error message when error occurs

# Variables
BUCKET_NAME="posts-assignment2"

# Store the base directory
BASE_DIR="$PWD"

# First check if we're in the correct directory
if [ ! -d "infra" ] || [ ! -d "bucket" ]; then
    echo "Error: Must run this script from the Assignment 2 directory"
    exit 1
fi

cd "${BASE_DIR}/infra"

# Try to refresh state first
echo "Refreshing Terraform state..."
terraform init -reconfigure || true

echo "Destroying main infrastructure..."
terraform destroy --auto-approve -refresh=false || {
    echo "First destroy attempt failed, retrying..."
    # Try destroy again
    terraform destroy --auto-approve -refresh=false
}

cd "${BASE_DIR}/bucket"

# Initialize bucket terraform
terraform init -reconfigure || true

echo "Destroying s3 bucket..."
# First empty the bucket
aws s3 rm s3://$BUCKET_NAME --recursive 2>/dev/null || true

# Remove all versions from the bucket
echo "Removing all object versions from S3 bucket..."
# Get all versions and delete them
VERSIONS=$(aws s3api list-object-versions \
    --bucket $BUCKET_NAME \
    --query 'Versions[].{Key:Key,VersionId:VersionId}' \
    --output json 2>/dev/null || echo "[]")

if [ "$VERSIONS" != "[]" ] && [ -n "$VERSIONS" ]; then
    echo "$VERSIONS" | jq -c '.[]' | while read -r item; do
        KEY=$(echo "$item" | jq -r '.Key')
        VERSION=$(echo "$item" | jq -r '.VersionId')
        if [ -n "$KEY" ] && [ -n "$VERSION" ]; then
            aws s3api delete-object \
                --bucket $BUCKET_NAME \
                --key "$KEY" \
                --version-id "$VERSION" 2>/dev/null || true
        fi
    done
fi

# Also delete any delete markers
DELETE_MARKERS=$(aws s3api list-object-versions \
    --bucket $BUCKET_NAME \
    --query 'DeleteMarkers[].{Key:Key,VersionId:VersionId}' \
    --output json 2>/dev/null || echo "[]")

if [ "$DELETE_MARKERS" != "[]" ] && [ -n "$DELETE_MARKERS" ]; then
    echo "$DELETE_MARKERS" | jq -c '.[]' | while read -r item; do
        KEY=$(echo "$item" | jq -r '.Key')
        VERSION=$(echo "$item" | jq -r '.VersionId')
        if [ -n "$KEY" ] && [ -n "$VERSION" ]; then
            aws s3api delete-object \
                --bucket $BUCKET_NAME \
                --key "$KEY" \
                --version-id "$VERSION" 2>/dev/null || true
        fi
    done
fi

# Now destroy with terraform
terraform destroy --auto-approve || {
    echo "Terraform destroy failed, cleaning up S3 bucket manually..."
    # Manually delete the S3 bucket
    aws s3api delete-bucket --bucket $BUCKET_NAME --region us-east-1 2>/dev/null || true
}

echo "Infrastructure destruction complete!"


