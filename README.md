## DevOps Assessment Project
A production-grade multi-account AWS architecture implementing microservices on EKS with CQRS pattern, demonstrating comprehensive DevOps, SRE, and Cloud Engineering practices.


## Architecture Overview

![AWS ECS](https://i.imgur.com/a/n2FMuHV.png)

Services Architecture
Reader Service (READ/DELETE Operations)

Django REST API for data retrieval
Handles GET and DELETE HTTP methods
Optimized for read-heavy workloads
Port: 8000

# Writer Service (CREATE/UPDATE Operations)

Django REST API for data manipulation
Handles POST, PUT, PATCH HTTP methods
Manages data integrity and validation
Port: 8000

# Shared RDS PostgreSQL Database

Single source of truth for both services
Automatic backups and point-in-time recovery
Encrypted at rest and in transit

## Prerequisites

AWS CLI v2.x
Docker 24.x
Docker Compose 2.x
Terraform 1.5.x
kubectl 1.28.x
Python 3.11+
Git 2.x