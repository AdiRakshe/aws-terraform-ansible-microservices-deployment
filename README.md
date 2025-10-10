# Clarification
## Section D
1. **Frontend and Backend service deployment accross multiple instances**
- At least 5 EC2 instances are deployed. 2 run Frontend containers, 2 run Backend containers, and 1 runs the Database container.
- An Applicaton Load Balancer is deployed that recives and load balacnes requests across the Frontend containers.
