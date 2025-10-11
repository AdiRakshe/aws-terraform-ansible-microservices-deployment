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

