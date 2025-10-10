# Clarification
## Section D
1. **Frontend and Backend service deployment across multiple instances**
- At least 5 EC2 instances are deployed. 2 run Frontend containers, 2 run Backend containers, and 1 runs the Database container.
- An Application Load Balancer is deployed that receives and load balances requests across the Frontend containers.
- A second Application Load Balancer is deployed, which receives and load-balances requests across the Backend containers.
- Requests to each service only go through their respective load balancer.
- Security Groups are configured to allow the load balancers to reach their respective services. The Security Groups only request from the public internet to reach the Frontend Service Load Balancer. 