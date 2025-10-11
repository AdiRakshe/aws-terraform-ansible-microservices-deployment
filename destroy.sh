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

