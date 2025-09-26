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

