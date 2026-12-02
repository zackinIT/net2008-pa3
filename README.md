#NET2008 Practical Assessment 3

This project uses Docker, Terraform, and Ansible to process a web server log and display the results through Nginx.

##Requirements

Docker
Terraform
Ansible with the community.docker collection
Python 3

#Running the Project

Type ./run.sh to build and set up everything automatically.

Visit http://localhost:8800/ to view the report.

View the JSON and XML reports at /summary.json and /summary.xml.

Run ./run.sh destroy to remove the infrastructure.

The results from testing and running the pipeline are saved in evidence/.
