# COSC2759 Assignment 2
- Full Name/Names: Sompong Charasai / Addy Rak
- Student ID/IDs: 3973143 / 3492003

</br>

## Overview
The purpose of the solution is to deploy the web application called Posts Application. The application is made up of multiple Docker containers spanning the frontend, backend, and database, which are distributed across 5 EC2 instances with load balancing. The web interface is the frontend, the backend responds to API requests, and the database is responsible for the application data.

The solution is implemented on AWS with the use of Terraform and Ansible, and is launched through a single command in the script (Deploy.sh), which takes care of the deployment automation.

The script asks for the user's AWS credentials, creates an SSH key pair, sets up the infrastructure with Terraform, sets up and configures all infrastructure with Ansible, and configures all infrastructure with Ansible, and deploys the application and data containers.

### Key Features
- **Infrastructure as Code**: Using Terraform for AWS infrastructure provisioning
- **Configuration Management**: Using Ansible for Docker installation and container deployment
- **High Availability**: Multiple instances with load balancing for frontend and backend services
- **Remote State Management**: S3 bucket for Terraform state management
- **CD Integration**: GitHub Actions workflow for automated deployment

### Explanation of the Architecture

1. **Shell Script (Deploy.sh)**
    - A bash script that automated the necessary steps to deploy the Posts Application on AWS
    - Handles AWS credentials configuration
    - Generates SSH key pairs automatically
    - Orchestrates Terraform and Ansible execution

2. **Infrastructure Provisioning (Terraform)**
    - **EC2 Instances**: 5 instances total (2 frontend, 2 backend, 1 database)
    - **Security Groups**:
        - SSH port (22) open to any IP address (0.0.0.0/0) Note:This is for educational purposes, it is set to any IP address.
        - HTTP port (80) open to public for frontend ALB
        - Port 8080 for backend services
        - Port 5432 for PostgreSQL database
    - **Load Balancers**: 2 Application Load Balancers for frontend and backend
    - **S3 Bucket**: Remote state management

3. **Configuration Management (Ansible)**
    - **Playbooks**:
        - db-playbook.yml: Configures database server
        - backend-playbook.yml: Configures backend servers
        - frontend-playbook.yml: Configures frontend servers
    - **Docker Installation**: Automated on all instances
    - **Container Deployment**: Using `rmitdominichynes/sdo-2025`images

4. **Container Architecture**
    - **Frontend Containers**
    (frontend-server-1, frontend-server-2):
        - Deployed on 2 EC2 instances
        - Exposed on port 8081
        - Connected to backend via ALB
    - **Backend Containers** (backend-server-1, backend-server-2):
        - Deployed on 2 EC2 instances
        - Running on port 8080
        - Connected to database
    - **Database Container** (db-server):
        - PostgreSQL on dedicated EC2 instance
        - Port 5432 with persistent storage
    - **Environment Variables**: Properly configured for inter-service communication

</br>

<!--Description of the Shell Script-->
## Steps to deploy the Posts Application

1. Clone the repository.
- SSH
```
git@github.com:rmit-computing-technologies/assignment-2-s3973143_s3492003.git
```
or 
- HTTPS
```
https://github.com/rmit-computing-technologies/assignment-2-s3973143_s3492003.git
```

2. We are a student using AWS Learning Academy, In AWS Canvas, start the AWS Learner Lab environment.

3. Click on "AWS Details" in the AWS Lab, then press the "Show button" in AWS CLI. Copy and paste the values of `aws_access_key_id`,`aws_secret_access_key` and `aws_session_token`
into the "credentials" file inside the ".aws" folder.

4. Run the deployment script.
- Mac User
```
bash Deploy.sh
```
or
```
./Deploy.sh
```

- Windows User
```
./Deploy.sh
```

5. Enter your AWS credentials by following the instructions.

6. Wait for the script to complete. (Note:`posts_Assignment2_key` and `posts_Assignment2_key.pub` are generated in the `infra folder` when you execute **"Deploy.sh"**.)

7. On the AWS EC2 console, select `Load Balancers` from the left navigation menu.

8. **It takes time for the `Target Groups` and `Targets` in the `Backend-ALB` and `Frontend-ALB` resource maps to show a healthy status (a green check mark), please press the refresh button and continue doing so until the healthy status is displayed with a green check mark.**

9. Copy the DNS name of `frontend-alb` and paste it into the address bar of your web browser to access the Posts Application website.

10. **Optional** - To delete the AWS services, just run the "DESTORY.sh" script, and everything will be cleaned up.

<!--Description of the GitHub Actions workflow-->
## GitHub Actions workflow

1. Go to the GitHub repository's `Settings` tab.

2. From the sidebar, navigate to `Secrets and variables`, then select `Actions`.

3. Click the `New repository secret button`.

4. Add the AWS credentials as secrets. We'll need to create secrets for `AWS_ACCESS_KEY_ID`,`AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, `POSTS_SSH_PRIVATE_KEY` and `POSTS_SSH_PUBLIC_KEY`

Note: `POSTS_SSH_PRIVATE_KEY` and `POSTS_SSH_PUBLIC_KEY`,
copy and set the file contents of **"posts_Assignment2_key"** and **"posts_Assignment2_key.pub"**, which are generated in the `infra folder` when you execute `Deploy.sh`.

5. The workflow is configured to run automatically on a push to the `main branch`.

6. We can monitor the progress on the `Actions` tab. A green checkmark indicates a successful run.

**Optional** - We may need to destroy the multi-instance service, please follow these steps:

1. Go to the "Actions" page and click "Posts Application CLEANUP Pipeline" in the left-hand navigation tab.

2. Click the Run workflow button, which is next to the blue text that reads: "This workflow has a workflow_dispatch event trigger."

3. Select "use workflow from Branch: main"

4. Click the green Run workflow button to start the destroy process.

**If we want to deploy the multi-instance next time, Please follow these steps:**

1. Go to the Actions page and click "Posts Application CD Pipeline" in the left-hand navigation tab.

2. Click the `Run workflow button`, which is next to the blue text that reads: "This workflow has a workflow_dispatch event trigger."

3. Select `use workflow from Branch: main`

4. Click the green `Run workflow` button to start the deployment process.

### Evidence of deploy and destroy with GitHub Actions

<img src="./image/Main-GitHub Action DEPLOY.jpeg">

</br>

<img src="./image/Main-GitHub Action destroy.jpeg">

</br>

### Confirming the application is working correctly
<!--Copying and Opening the Frontend-ALB DNS Name to Access Posts Applications.-->
<img src="./image/Main_Part_record.gif">

</br>

## Clarification of the feature branch for Section A-D
- We are completing the development portion of the respective verification/confirmation items on each `feature/SectionA-D` branch.

# Running The Services Locally (In Docker)
- Switch to the `feature/Instructor-shared-code` branch and execute the following steps.

1. Start all services with Docker Compose:
```
docker compose up -d
```

2. Access the services:
   - **Frontend Posts Service**: http://localhost8081
   - **Backend Posts Service**: http://localhost:8080

3. Stop all services:
```
docker compose down
```

## The Posts Application was tested by running a Docker container locally
<!--Check on localhost using Docker-->
<img src="./image/A2-system-localhost.gif">

</br>

# References
- **GitHub Organization:**
https://classroom.github.com/assignment-invitations/5ff101accd5e01e6dbff3408ef2ef9d4/status

- **GitHub Actions:**
https://docs.github.com/en/actions

- **Terraform Documentation:**
https://developer.hashicorp.com/terraform/docs

- **Ansible Documentation:**
https://docs.ansible.com

- **AWS Documentation:**
https://docs.aws.amazon.com

- **Docker Documentation:**
https://docs.docker.com

- **Docker Hub:**
https://hub.docker.com/r/rmitdominichynes/sdo-2025/tags
