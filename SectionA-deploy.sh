#!/bin/bash
# Deploy Backend and Database containers on a single EC2 instance

set -e # exit on any error

trap 'echo "An error occured. Exiting..."' ERR # display error message when error occurs

# input aws credentials
echo -e "\nEnter AWS Access Key ID (leave blank for existing creds):"
read AWS_ACCESS_KEY_ID
echo -e "\nEnter AWS Secret Access Key (leave blank for existing creds):"
read AWS_SECRET_ACCESS_KEY
echo -e "\nEnter AWS Session Token (leave blank for existing creds):"
read AWS_SESSION_TOKEN
echo -e "\nEnter Default Region (leave blank for existing creds):" # e.g. us-east-1
read AWS_DEFAULT_REGION

# load existing credentials if available
if [ -f ~/.aws/credentials ]; then
    EXISTING_ACCESS_KEY_ID=$(grep 'aws_access_key_id' ~/.aws/credentials | sed 's/.*aws_access_key_id *= *//' | sed 's/ *$//')
    EXISTING_SECRET_ACCESS_KEY=$(grep 'aws_secret_access_key' ~/.aws/credentials | sed 's/.*aws_secret_access_key *= *//' | sed 's/ *$//')
    EXISTING_SESSION_TOKEN=$(grep 'aws_session_token' ~/.aws/credentials | sed 's/.*aws_session_token *= *//' | sed 's/ *$//')
fi

if [ -f ~/.aws/config ]; then
    EXISTING_DEFAULT_REGION=$(grep 'region' ~/.aws/config | sed 's/.*region *= *//' | sed 's/ *$//')
fi

# if inputs are blank then use existing credentials
if [ -z "$AWS_ACCESS_KEY_ID" ]; then
    AWS_ACCESS_KEY_ID=$EXISTING_ACCESS_KEY_ID
fi

if [ -z "$AWS_SECRET_ACCESS_KEY" ]; then
    AWS_SECRET_ACCESS_KEY=$EXISTING_SECRET_ACCESS_KEY
fi

if [ -z "$AWS_SESSION_TOKEN" ]; then
    AWS_SESSION_TOKEN=$EXISTING_SESSION_TOKEN
fi

if [ -z "$AWS_DEFAULT_REGION" ]; then
    AWS_DEFAULT_REGION=$EXISTING_DEFAULT_REGION
fi

# populate the credentials file
cat <<EOL > ~/.aws/credentials
[default]
aws_access_key_id=$AWS_ACCESS_KEY_ID
aws_secret_access_key=$AWS_SECRET_ACCESS_KEY
aws_session_token=$AWS_SESSION_TOKEN
EOL

# populate the config file
cat <<EOL > ~/.aws/config
[default]
region=$AWS_DEFAULT_REGION
EOL

# get the identity of the user who is logged in
echo "Testing AWS credentials"
aws sts get-caller-identity
echo

cd infra

path_to_ssh_key="posts_Assignment2_key"
# Only generate SSH key if it doesn't exist
if [ ! -f "${path_to_ssh_key}" ]; then
    echo "Generating new SSH key..."
    ssh-keygen -t ed25519 -f "${path_to_ssh_key}" -N ""
else
    echo "Using existing SSH key at ${path_to_ssh_key}"
fi
# set secure permissions for SSH private key
chmod 600 "${path_to_ssh_key}"

# create the EC2 infrastructure with Terraform
echo "Initialising Terraform..."
terraform init -reconfigure
echo "Validating Terraform configuration..."
terraform validate
echo "Applying Terraform configuration to create EC2 instance..."
terraform apply --auto-approve

echo -e "\nWaiting for EC2 instance to be ready...Please wait approximately 60 seconds\n"

# Get the public hostname of the deployed EC2 instance
backend_public_hostname=$(terraform output -raw backend_public_hostname)
# check if the backend public hostname is empty
if [ -z "${backend_public_hostname}" ]; then
echo "Failed to get backend instance public hostname from Terraform output"
exit 1
fi

# Get the backend URL for display
backend_url=$(terraform output -raw backend_url)

cd ..

# Setup paths for Ansible
path_to_ssh_key="infra/posts_Assignment2_key"
backend_playbook_path="ansible/backend-playbook.yml"
ansible_inventory_path="infra/ansible-inventory.yml"

# Test SSH connectivity before running Ansible
echo "Testing SSH connectivity to backend server..."
echo "Testing connection to ${backend_public_hostname}..."
ssh -i "${path_to_ssh_key}" -o StrictHostKeyChecking=no -o ConnectTimeout=10 ubuntu@"${backend_public_hostname}" 'echo "Connection successful"' || {
    echo "Failed to connect to ${backend_public_hostname}. Waiting 300 more seconds..."
    sleep 300
    # Retry connection
    ssh -i "${path_to_ssh_key}" -o StrictHostKeyChecking=no -o ConnectTimeout=10 ubuntu@"${backend_public_hostname}" 'echo "Connection successful"' || {
        echo "Warning: SSH connection may not be fully established yet"
    }
}

# Run Ansible playbook to deploy Backend and Database containers
echo "Running Ansible playbook to deploy Backend and Database containers..."
ansible-playbook "${backend_playbook_path}" -i "${ansible_inventory_path}" --private-key="${path_to_ssh_key}"

# Deployment summary
echo "Deployment completed successfully"
