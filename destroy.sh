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

