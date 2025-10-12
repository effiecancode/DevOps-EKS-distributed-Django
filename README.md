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
- **Infrastructure as Code**: Complete Terraform automation
- **CI/CD Pipeline**: GitHub Actions with automated testing and deployment
- **Container Orchestration**: AWS ECS Fargate with auto-scaling
- **Load Balancing**: Application Load Balancer with SSL termination
- **Service Discovery**: ECS native service discovery

### Security & Compliance
- **Network Security**: VPC with private subnets, security groups
- **Data Encryption**: RDS encryption at rest and in transit
- **SSL/TLS**: ACM certificates with automatic renewal
- **IAM**: Least privilege access with role-based permissions
- **Secrets Management**: AWS Systems Manager Parameter Store

### Observability
- **Monitoring**: CloudWatch metrics and alarms
- **Logging**: Centralized logging with CloudWatch Logs
- **Health Checks**: Application and infrastructure health monitoring
- **Alerting**: Automated notifications for critical events

### Performance & Scalability
- **Auto Scaling**: ECS service auto-scaling based on CPU/memory
- **Database**: RDS with automated backups and point-in-time recovery
- **Caching**: Optimized for read-heavy workloads
- **Resource Optimization**: Container resource limits and reservations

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

## ☁️ AWS Deployment

### Infrastructure Provisioning

```bash
# 1. Configure AWS credentials
aws configure

# 2. Initialize Terraform
cd infrastructure/terraform
terraform init

# 3. Plan deployment
terraform plan -var-file="terraform.tfvars"

# 4. Deploy infrastructure
terraform apply
```

### Environment Configuration

| Environment | Domain | Purpose |
|-------------|--------|----------|
| **Development** | localhost:8000/8001 | Local development |
| **UAT** | api.effiecancode.buzz | User acceptance testing |
| **Production** | api-prod.effiecancode.buzz | Production workloads |

## Monitoring & Observability

### CloudWatch Dashboards
- **Application Metrics**: Request rates, response times, error rates
- **Infrastructure Metrics**: CPU, memory, network utilization
- **Database Metrics**: Connection count, query performance

### Alerting Thresholds

| Metric | Threshold | Action |
|--------|-----------|--------|
| ECS CPU Utilization | > 80% | Scale out tasks |
| ECS Memory Utilization | > 80% | Scale out tasks |
| ALB Unhealthy Targets | > 0 | Immediate alert |
| RDS CPU Utilization | > 80% | Performance alert |
| Application Error Rate | > 5% | Critical alert |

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