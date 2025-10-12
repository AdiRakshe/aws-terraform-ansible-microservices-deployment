#!/bin/bash

set -e # exit on any error

trap 'echo "An error occured. Exiting..."' ERR # display error message when error occurs

# input aws credentials
printf "\nEnter AWS Access Key ID (leave blank for existing creds):\n"
read AWS_ACCESS_KEY_ID
printf "\nEnter AWS Secret Access Key (leave blank for existing creds):\n"
read AWS_SECRET_ACCESS_KEY
printf "\nEnter AWS Session Token (leave blank for existing creds):\n"
read AWS_SESSION_TOKEN
printf "\nEnter Default Region (leave blank for existing creds):\n" # e.g. us-east-1
read AWS_DEFAULT_REGION

# load existing credentials if available
if [ -f ~/.aws/credentials ]; then
    EXISTING_ACCESS_KEY_ID=$(grep 'aws_access_key_id' ~/.aws/credentials | sed 's/.*aws_access_key_id *= *//' | sed 's/ *$//')
    EXISTING_SECRET_ACCESS_KEY=$(grep 'aws_secret_access_key' ~/.aws/credentials | sed 's/.*aws_secret_access_key *= *//' | sed 's/ *$//')
    EXISTING_SESSION_TOKEN=$(grep 'aws_session_token' ~/.aws/credentials | sed 's/.*aws_session_token *= *//' | sed 's/ *$//')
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


path_to_ssh_key="$PWD/infra/posts_Assignment2_key"
# Only generate SSH key if it doesn't exist
if [ ! -f "${path_to_ssh_key}" ]; then
    echo "Generating new SSH key..."
    ssh-keygen -t ed25519 -f "${path_to_ssh_key}" -N ""
else
    echo "Using existing SSH key at ${path_to_ssh_key}"
fi
# set secure permissions for SSH private key
chmod 600 "${path_to_ssh_key}"

cd bucket

# create the S3 bucket infrastructure
echo "Initialising Terraform..."
terraform init -reconfigure
echo "Validating Terraform configuration..."
terraform validate
echo "Applying Terraform configuration..."
terraform apply --auto-approve

cd ../infra

# create the EC2 infrastructure (load balancer requires some patience to be made)
echo "Initialising Terraform..."
terraform init -reconfigure
echo "Validating Terraform configuration..."
terraform validate
echo "Applying Terraform configuration..."
terraform apply --auto-approve

printf "\nPlease wait approximately 300 seconds for EC2 instances to fully initialize...\n"



# Get required Terraform outputs for Ansible playbooks
db_public_hostname=$(terraform output -raw db_public_hostname)
# check if the db public hostname is empty
if [ -z "${db_public_hostname}" ]; then
echo "Failed to get db instance public hostname from Terraform output"
exit 1
fi
backend_alb_dns=$(terraform output -raw backend_lb_dns)
# check if the backend ALB DNS is empty
if [ -z "${backend_alb_dns}" ]; then
echo "Failed to get backend ALB DNS from Terraform output"
exit 1
fi

cd ..

# Store the base directory path
BASE_DIR="$PWD"
db_playbook_path="${BASE_DIR}/ansible/db-playbook.yml"
backend_playbook_path="${BASE_DIR}/ansible/backend-playbook.yml"
frontend_playbook_path="${BASE_DIR}/ansible/frontend-playbook.yml"
ansible_inventory_path="${BASE_DIR}/infra/ansible-inventory.yml"
ssh_key_path="${BASE_DIR}/infra/posts_Assignment2_key"

# Verify SSH key exists and has correct permissions
if [ ! -f "${ssh_key_path}" ]; then
    echo "Error: SSH key not found at ${ssh_key_path}"
    exit 1
fi

# Set proper permissions for SSH key
chmod 600 "${ssh_key_path}"

# Test SSH connectivity before running Ansible
echo "Testing SSH connectivity to instances..."
while IFS= read -r host; do
    # Skip empty lines and trim whitespace
    host=$(echo "${host}" | tr -d '\r\n' | xargs)
    if [ -n "${host}" ]; then
        echo "Testing connection to ${host}..."
        ssh -i "${ssh_key_path}" -o StrictHostKeyChecking=no -o ConnectTimeout=10 ubuntu@"${host}" 'echo "Connection successful"' || {
            echo "Failed to connect to ${host}. Waiting 30 more seconds..."
            sleep 30
        }
    fi
done < <(grep 'ansible_host:' "${ansible_inventory_path}" | awk '{print $2}' | head -5)

# run ansible playbook commands
echo "Running Ansible db-playbook..."
ansible-playbook "${db_playbook_path}" -i "${ansible_inventory_path}" --private-key="${ssh_key_path}"
echo "Running Ansible backend-playbook..."
ansible-playbook "${backend_playbook_path}" -i "${ansible_inventory_path}" --private-key="${ssh_key_path}" --extra-vars "db_hostname=${db_public_hostname}"
echo "Running Ansible frontend-playbook..."
ansible-playbook "${frontend_playbook_path}" -i "${ansible_inventory_path}" --private-key="${ssh_key_path}" --extra-vars "backend_alb_dns=${backend_alb_dns}"
