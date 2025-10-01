# Clarification
## Section C
1. **Deployment of containers on separate EC2 instances**
- The Terraform configuration sets up 3 EC2 instances. Security Groups are configured to allow traffic on the required ports between instances.
- Only the Frontend Service is publicly reachable.

2. **GitHub Actions workflow to deploy infrastructure and application**
- A GitHub Actions workflow has been created, that automatically fully provisions our AWS infrastructure, and provisions the containers.
- No hardcoding of personal AWS credentials.

## Evidence
- The Frontend, Backend, and
Database containers are all deployed on separate EC2 instances.

- **Please refresh the status 50-100 times until all three EC2 instances show `2/2 checks passed`, as it takes time for the status to update**

</br>

- A Github Actions Workflow exists in the repository that fully automates the deployment process. It sets up all required AWS infrastructure, and runs the services on it.

- **AWS Credentials must not be hardcoded or committed to the repository. If AWS Credentials have been committed to the repository, this section will receive a zero**

- **This workflow must only run on the `main` branch**

</br>
