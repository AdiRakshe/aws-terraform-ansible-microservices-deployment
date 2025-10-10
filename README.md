# Clarification
## Section D
1. **Frontend and Backend service deployment across multiple instances**
- At least 5 EC2 instances are deployed. 2 run Frontend containers, 2 run Backend containers, and 1 runs the Database container.
- An Application Load Balancer is deployed that receives and load balances requests across the Frontend containers.
- A second Application Load Balancer is deployed, which receives and 