# Clarification
## Section A
1. **Bash script to automate deployment**
- Our script should be easy to read, logically structured, and include meaningful comments that explain essential parts of the code. Avoid clutter, inconsistent formatting, or unclear code.
2. **The Backend Service and Database containers**
- The Terraform configuration sets up an EC2 instance. This instance can be publicly reached with HTTP requests.
- Ansible starts up the Backend and Database containers. The Backend container has the correct environment variables to be able to connect to the Database Container.

## Evidence
The Backend Service and Database containers are deployed on at least one EC2 instance:

a. The Backend Container can successfully connect to
the Database Container.

<image src="./image/SectionA-ssh-fast.png">

</br>

<image src="./image/SectionA-ssh-last.png">

</br>

<image src="./image/SectionA-backend-db.png">

</br>

b. The Backend Container can be reached with HTTP
requests from the public Internet.

<image src="./image/SectionA-HTTP.png">

</br>

- Check the EC2 instance of SectionA from the AWS console.

<image src="./image/SectionA-AWS.png">
