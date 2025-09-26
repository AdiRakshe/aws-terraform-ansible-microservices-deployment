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
