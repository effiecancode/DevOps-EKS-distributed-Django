# Enterprise-Grade ECS Microservices Platform

> **Production-ready microservices architecture** implementing CQRS pattern on AWS ECS with comprehensive DevOps automation, monitoring, and security best practices.

## Architecture Overview

![AWS Architecture](https://i.imgur.com/ACkVRNi.png)

### CQRS Implementation

| Service | Responsibility | Operations | Port | Optimization |
|---------|---------------|------------|------|-------------|
| **Reader Service** | Data Retrieval | `GET` GET /books/, GET /books/{id}/ | 8000 | Read-heavy workloads, caching |
| **Writer Service** | Data Manipulation | `POST` /books/create/, `PUT` /books/{id}/update/, `DELETE` /books/{id}/delete/| 8001 | Write consistency, validation |

## Key Features

### DevOps & Infrastructure
- **Infrastructure as Code**: 21-module Terraform architecture with enterprise-grade automation
- **CI/CD Pipeline**: GitHub Actions with automated testing and deployment
- **Container Orchestration**: Dual ECS Fargate services with independent scaling
- **Load Balancing**: Application Load Balancer with path-based routing for microservices
- **Service Discovery**: ECS native service discovery with health checks

### Security & Compliance
- **Network Security**: 3-tier VPC architecture with multi-layered security groups
- **Web Application Firewall**: WAF v2 with custom security rules
- **Data Encryption**: RDS encryption at rest and in transit
- **SSL/TLS**: ACM certificates with automatic renewal and validation
- **IAM**: Least privilege access with role-based permissions
- **Secrets Management**: AWS Secrets Manager with rotation capabilities
- **Audit Logging**: CloudTrail with S3 storage and integrity validation
- **Network Monitoring**: VPC Flow Logs with S3 archival

### Observability
- **Monitoring**: Dedicated CloudWatch ECS monitoring with custom dashboards
- **Logging**: Centralized logging with CloudWatch Logs and structured log streams
- **Health Checks**: Application and infrastructure health monitoring with ALB integration
- **Alerting**: Multi-tier alerting system with email notifications
- **Performance Metrics**: CPU, memory, network, and application-level metrics
- **Audit Trail**: Complete infrastructure change tracking via CloudTrail

### Performance & Scalability
- **Auto Scaling**: ECS service auto-scaling with Auto Scaling Groups
- **Content Delivery**: CloudFront CDN with global edge locations
- **Database**: Multi-AZ RDS with automated backups and point-in-time recovery
- **Caching**: Optimized for read-heavy workloads with CloudFront caching
- **Resource Optimization**: Container resource limits and reservations
- **Load Distribution**: Path-based routing for optimal service separation

## Quick Start

### Prerequisites

| Tool | Version | Purpose |
|------|---------|----------|
| AWS CLI | v2.x | AWS resource management |
| Docker | 24.x+ | Container runtime |
| Docker Compose | 2.x+ | Local orchestration |
| Terraform | 1.5.x+ | Infrastructure provisioning |
| Python | 3.11+ | Application runtime |
| Git | 2.x+ | Version control (Git Flow) |

### One-Command Setup

```bash
# Clone and setup the project
git clone <repository-url>
cd DevOps-ECS-distributed-Django
make setup  # Sets up environment, installs dependencies
```

## Local Development

### Environment Setup

```bash
# 1. Create environment file
cp app/.env.example app/.env

# 2. Configure database connection
vim app/.env  # Update database credentials

# 3. Start services
docker-compose up -d

# 4. Run migrations
docker-compose exec reader-service python manage.py migrate
docker-compose exec writer-service python manage.py migrate
```

### Service Endpoints

| Service | URL | Health Check |
|---------|-----|-------------|
| Reader Service | http://localhost:8000 | http://localhost:8000/health/ |
| Writer Service | http://localhost:8001 | http://localhost:8001/health/ |

### Development Commands

```bash
# View logs
docker-compose logs -f [service-name]

# Execute commands in containers
docker-compose exec reader-service python manage.py shell
docker-compose exec writer-service python manage.py createsuperuser

# Run tests
docker-compose exec reader-service python manage.py test
docker-compose exec writer-service python manage.py test
```

## 🏗️ Infrastructure Architecture

### Terraform Module Breakdown

Our infrastructure consists of **21 specialized Terraform modules** providing enterprise-grade AWS architecture:

#### **Core Infrastructure (5 modules)**
- **VPC**: 3-tier network architecture with public, private app, and private data subnets
- **Security Groups**: Multi-layered security with least-privilege access
- **NAT Gateway**: Secure outbound internet access for private subnets
- **Route 53**: DNS management with health checks
- **ACM**: SSL/TLS certificate automation with validation

#### **Compute & Container Services (4 modules)**
- **ECS**: Dual Fargate services with independent task definitions
- **ECS Roles**: IAM roles with granular permissions for task execution
- **ECR**: Container registries for reader and writer services
- **Auto Scaling Groups**: Dynamic scaling based on demand

#### **Data & Storage (3 modules)**
- **RDS**: PostgreSQL with Multi-AZ deployment capability
- **S3**: VPC Flow Logs storage with lifecycle policies
- **Secrets Manager**: Secure credential storage with rotation

#### **Security & Compliance (3 modules)**
- **WAF**: Web Application Firewall with custom security rules
- **CloudTrail**: Comprehensive audit logging and compliance
- **VPC Flow Logs**: Network traffic monitoring and analysis

#### **Monitoring & Observability (3 modules)**
- **CloudWatch**: Custom dashboards and metric collection
- **CloudWatch ECS**: Specialized ECS monitoring and alerting
- **Log Groups**: Centralized logging with retention policies

#### **Performance & CDN (3 modules)**
- **Application Load Balancer**: Path-based routing with health checks
- **CloudFront**: Global CDN with edge caching
- **Target Groups**: Service-specific load balancing

### Network Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Internet Gateway                     │
└─────────────────────┬───────────────────────────────────────┘
                      │
┌─────────────────────┴───────────────────────────────────────┐
│                    Public Subnets (2 AZs)                  │
│  ┌─────────────────┐              ┌─────────────────────┐   │
│  │   NAT Gateway   │              │  Application LB     │   │
│  │      AZ-1       │              │     (SSL Term)      │   │
│  └─────────────────┘              └─────────────────────┘   │
└─────────────────────┬───────────────────┬───────────────────┘
                      │                   │
┌─────────────────────┴───────────────────┴───────────────────┐
│                 Private App Subnets (2 AZs)                │
│  ┌─────────────────┐              ┌─────────────────────┐   │
│  │  ECS Service 1  │              │  ECS Service 2      │   │
│  │ (Reader-8000)   │              │ (Writer-8000)       │   │
│  └─────────────────┘              └─────────────────────┘   │
└─────────────────────┬───────────────────┬───────────────────┘
                      │                   │
┌─────────────────────┴───────────────────┴───────────────────┐
│                Private Data Subnets (2 AZs)                │
│  ┌─────────────────┐              ┌─────────────────────┐   │
│  │   RDS Primary   │              │   RDS Standby       │   │
│  │   PostgreSQL    │              │   (Multi-AZ)        │   │
│  └─────────────────┘              └─────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

### Configuration Management

**40+ Configurable Variables** including:
- Environment-specific settings (UAT/Production)
- Network CIDR blocks and subnet configurations
- Database parameters and scaling options
- Security settings and compliance controls
- Monitoring thresholds and alerting preferences

## ☁️ AWS Deployment

### Infrastructure Provisioning

```bash
# 1. Configure AWS credentials
aws configure

# 2. Navigate to environment-specific configuration
cd infrastructure/terraform/envs/uat  # or prod

# 3. Initialize Terraform
terraform init

# 4. Validate configuration
terraform validate
./validate.sh  # Custom validation script

# 5. Plan deployment
terraform plan -var-file="terraform.tfvars"

# 6. Deploy infrastructure
terraform apply

# 7. Verify deployment
terraform output
```

### Environment Configuration

| Environment | Domain | Purpose | Infrastructure |
|-------------|--------|---------|----------------|
| **Development** | localhost:8000/8001 | Local development | Docker Compose |
| **UAT** | api.effiecancode.buzz | User acceptance testing | Full AWS stack |
| **Production** | api-prod.effiecancode.buzz | Production workloads | Multi-AZ deployment |

### Infrastructure Outputs

Terraform provides **15+ critical outputs** for CI/CD integration:

```bash
# Key infrastructure endpoints
terraform output website_url              # https://api.effiecancode.buzz
terraform output alb_dns_name             # ALB endpoint
terraform output rds_endpoint             # Database connection
terraform output ecr_repository_reader_url # Reader service registry
terraform output ecr_repository_writer_url # Writer service registry
terraform output cloudfront_domain_name   # CDN endpoint
terraform output ecs_cluster_name         # ECS cluster identifier
terraform output vpc_flow_logs_bucket_name # Security logging bucket
```

## Monitoring & Observability

### CloudWatch Dashboards
- **Application Metrics**: Request rates, response times, error rates
- **Infrastructure Metrics**: CPU, memory, network utilization
- **Database Metrics**: Connection count, query performance

### Alerting Thresholds

| Metric | Threshold | Action | Module |
|--------|-----------|--------|--------|
| ECS CPU Utilization | > 80% | Scale out tasks | cloudwatch-ecs.tf |
| ECS Memory Utilization | > 80% | Scale out tasks | cloudwatch-ecs.tf |
| ALB Unhealthy Targets | > 0 | Immediate alert | cloudwatch.tf |
| RDS CPU Utilization | > 80% | Performance alert | cloudwatch.tf |
| Application Error Rate | > 5% | Critical alert | cloudwatch.tf |
| WAF Blocked Requests | > 100/min | Security alert | waf.tf |
| CloudTrail API Calls | Anomaly | Audit alert | cloudtrail.tf |

### Log Aggregation
```bash
# View application logs
aws logs tail /ecs/reader-service --follow
aws logs tail /ecs/writer-service --follow

# Query logs with insights
aws logs start-query --log-group-name /ecs/reader-service \
  --start-time 1609459200 --end-time 1609545600 \
  --query-string 'fields @timestamp, @message | filter @message like /ERROR/'
```

## Security

### Network Security
- **VPC Isolation**: Services deployed in private subnets
- **Security Groups**: Restrictive inbound/outbound rules
- **NAT Gateway**: Secure outbound internet access

### Data Protection
- **Encryption at Rest**: RDS and EBS volumes encrypted
- **Encryption in Transit**: SSL/TLS for all communications
- **Backup Strategy**: Automated daily backups with 7-day retention

### Access Control
- **IAM Roles**: Service-specific roles with minimal permissions
- **Secrets Management**: Database credentials in AWS Systems Manager
- **API Security**: Rate limiting and input validation

## Project Structure

```
DevOps-ECS-distributed-Django/
├── 📁 .github/workflows/     # CI/CD pipeline definitions
├── 📁 ansible/               # Configuration management
├── 📁 app/                   # Application source code
│   ├── 📁 reader-service/    # CQRS read operations
│   ├── 📁 writer-service/    # CQRS write operations
│   └── 📄 requirements.txt   # Python dependencies
├── 📁 infrastructure/        # Infrastructure as Code
│   └── 📁 terraform/         # AWS resource definitions
│       ├── 📁 envs/          # Environment-specific configs
│       │   ├── 📁 uat/       # UAT environment
│       │   └── 📁 prod/      # Production environment
│       └── 📁 modules/       # 21 Terraform modules
│           ├── 📄 vpc.tf     # Network architecture
│           ├── 📄 ecs.tf     # Container orchestration
│           ├── 📄 rds.tf     # Database management
│           ├── 📄 alb.tf     # Load balancing
│           ├── 📄 waf.tf     # Web application firewall
│           ├── 📄 cloudfront.tf # CDN distribution
│           ├── 📄 cloudwatch.tf # Monitoring
│           ├── 📄 cloudtrail.tf # Audit logging
│           ├── 📄 secretsmanager.tf # Credential management
│           └── 📄 ... (12 more modules)
├── 📁 scripts/               # Automation scripts
├── 📄 docker-compose.yml     # Local development setup
├── 📄 ecs-monitoring.md      # Monitoring documentation
└── 📄 README.md
```

## Testing

### Test Strategy
- **Unit Tests**: Individual component testing
- **Integration Tests**: Service interaction testing
- **End-to-End Tests**: Complete workflow validation
- **Load Tests**: Performance and scalability validation

### Running Tests

```bash
# Unit tests
docker-compose exec reader-service python manage.py test
docker-compose exec writer-service python manage.py test

# Integration tests
pytest tests/integration/

# Load tests
locust -f tests/load/locustfile.py --host=http://localhost:8000
```

## API Documentation

### Reader Service Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/books/` | List all books |
| GET | `/books/{id}/` | Retrieve specific book |
| GET | `/health/` | Health check |

### Writer Service Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/books/create/` | Create new book |
| PUT | `/books/{id}/update/` | Update entire book |
| DELETE | `/books/{id}/delete/` | Delete specific book |
| GET | `/health/` | Health check |

### Example API Usage

```bash
# Create book (Writer Service)
curl -X POST https://api.effiecancode.buzz/books/create/ \
  -H "Content-Type: application/json" \
  -d '{"title": "Sample Book", "author": "Author Name", "description": "Book description"}'

# Retrieve books (Reader Service)
curl https://api.effiecancode.buzz/books/

# Retrieve specific book (Reader Service)
curl https://api.effiecancode.buzz/books/1/

# Update book (Writer Service)
curl -X PUT https://api.effiecancode.buzz/books/1/update/ \
  -H "Content-Type: application/json" \
  -d '{"title": "Updated Title", "author": "Updated Author", "description": "Updated description"}'

# Delete book (Writer Service)
curl -X DELETE https://api.effiecancode.buzz/books/1/delete/
```

---

## Contributing

### Git Workflow
This project uses **Git Flow** for branch management:

```bash
# Initialize git flow
git flow init

# Start a new feature
git flow feature start amazing-feature

# Finish a feature
git flow feature finish amazing-feature

# Start a release
git flow release start 1.0.0

# Start a hotfix
git flow hotfix start critical-fix
```

### Commit Standards
Use the automated commit script for consistent commit messages:

```bash
# Use commit.py for standardized commits
python commit.py

# This will prompt you for:
# - Commit type (feat, fix, docs, style, refactor, test, chore)
# - Scope (optional)
# - Description
# - Breaking changes (if any)
```

### Contribution Steps
1. Fork the repository
2. Initialize Git Flow: `git flow init`
3. Start a feature: `git flow feature start your-feature-name`
4. Make your changes
5. Commit using: `python commit.py`
6. Finish the feature: `git flow feature finish your-feature-name`
7. Push to your fork: `git push origin develop`
8. Open a Pull Request to the `develop` branch

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.