# Clarification
## Section D
1. **Frontend and Backend service deployment across multiple instances**
- At least 5 EC2 instances are deployed. 2 run Frontend containers, 2 run Backend containers, and 1 runs the Database container.
- An Application Load Balancer is deployed that receives and load balances requests across the Frontend containers.
- A second Application Load Balancer is deployed, which receives and load-balances requests across the Backend containers.
- Requests to each service only go through their respective load balancer.
- Security Groups are configured to allow the load balancers to reach their respective services. The Security Groups only request from the public internet to reach the Frontend Service Load Balancer.

2. **S3 bucket remote backend**
- Use an S3 bucket to store our Terraform state instead of keeping it locally.
- Make sure the bucket is set up correctly and is easy to identify for this project.
- Show that our Terraform project is configured to connect to the S3 bucket.
- Confirm that the state file actually ends up in S3 and not just on our computer.
- Provide a brief note or comment explaining that S3 is being used as the remote backend.

## Evidence
Frontend and Backend service are both deployed across multiple instances:

a. Requests to the Frontend Service are load balanced by an Application Load Balancer.

</br>

<image src="./image/SectionD-frontend-alb.png">

</br>
<image src="./image/SectionD-frontend ALB-public.png">

</br>

b. Requests to the Backend Service are load balanced by an Application Load Balancer.

</br>

<image src="./image/SectionD-backend-alb.png">

</br>

<image src="./image/SectionD-LB.png">

- S3 bucket remote backend is used for Terraform state.

</br>

<image src="./image/SectionD-S3.png">

</br>

<image src="./image/SectionD-S3-state.png">

</br>

<image src="./image/SectionD-S3-state file.png">

</br>

- Check the EC2 instance of SectionD from the AWS console.

</br>

<image src="./image/SectionD-instances.png">
