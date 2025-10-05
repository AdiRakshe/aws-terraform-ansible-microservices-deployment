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

**I took a screenshot of an `SSH connection to an EC2 instance`, but the image is very wide horizontally. I specified the height and width to display it on `GitHub`, but it isn't showing up correctly and is just displaying a `'?' mark`. Please check `image/SectionA-SSH.png` for the more details.**

- I have pasted the simplified version below.

<image src="./image/SectionA-SSH-new.png">

</br>

<image src="./image/SectionA-db-log.png">

</br>

<image src="./image/SectionA-db-log2.png">

</br>

b. The Backend Container can be reached with HTTP
requests from the public Internet.

<image src="./image/SectionA-HTTP.png">

</br>

- Check the EC2 instance of SectionA from the AWS console.

<image src="./image/SectionA-5.png">
