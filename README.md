# Project 4: Serverless Security Alert System on AWS

![AWS](https://img.shields.io/badge/AWS-%23232F3E.svg?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-%232496ED.svg?style=for-the-badge&logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/Python-%233776AB.svg?style=for-the-badge&logo=python&logoColor=white)

## 🎯 Project Objective

This project implements a fully automated, serverless security log analysis system on AWS. The system is designed to detect suspicious activity in real-time by analyzing log files uploaded to an S3 bucket.

---

## ⚙️ Architecture and Workflow

The system follows an event-driven architecture, ensuring efficiency and low cost.

1.  **Ingestion (S3):** A log file (e.g., `access.log`) is uploaded to an AWS S3 bucket.
2.  **Trigger (S3 Event):** The file upload automatically triggers an event notification.
3.  **Processing (Lambda):** An AWS Lambda function, deployed as a Docker container image, is activated by the event.
4.  **Analysis:** The function downloads the log file and analyzes it using Python to identify the top 10 most frequent IP addresses.
5.  **Observability (CloudWatch):** The result of the analysis is printed to Amazon CloudWatch Logs for monitoring and review.

[.log File] -> [AWS S3 Bucket] -> [Event] -> [AWS Lambda] -> [Python Analysis] -> [Amazon CloudWatch]


---

## 🛠️ Technologies and Skills Demonstrated

This project demonstrates proficiency in a modern and in-demand tech stack within the Cloud and DevOps sector.

* **Infrastructure as Code (IaC):**
    * **Terraform:** The entire AWS infrastructure (S3, IAM Roles, Lambda, ECR) is defined and managed as code, allowing for repeatable and consistent deployments.
* **Serverless Computing:**
    * **AWS Lambda:** Use of Functions as a Service for data processing without managing servers.
* **Containers:**
    * **Docker:** Creation of a `Dockerfile` to package the application.
    * **Amazon ECR:** Storage and management of the container image in a private registry.
* **Development & Scripting:**
    * **Python:** Scripting for data analysis (IP counting).
* **Cloud (AWS):**
    * **S3:** Object storage and event trigger configuration.
    * **IAM:** Management of roles and permissions following the principle of least privilege.
    * **CloudWatch:** Monitoring and log aggregation.

---

## 🚀 Deployment and Execution

1.  Configure AWS credentials.
2.  Navigate to the `terraform/` directory and run `terraform init`.
3.  Execute the two-phase deployment process to create the ECR repository and then build/push the Docker image.
4.  Run `terraform apply` a final time to deploy the Lambda function.
5.  Upload a `.log` file to the S3 bucket to test the system.
