# ECS Cluster Monitoring

## AWS Native Monitoring (Production)

### CloudWatch Metrics
- **ECS Service**: CPU/Memory utilization, task count
- **ALB**: Request count, response time, error rates
- **RDS**: Database connections, CPU, storage

### CloudWatch Alarms
- ECS CPU > 80%
- ECS Memory > 80%
- ALB unhealthy targets > 0
- RDS CPU > 80%

### Setup
```bash
cd infrastructure/terraform/envs/uat
terraform apply
```

## Container Insights
Enabled in ECS task definition:


## Prometheus on ECS (Advanced)
For custom metrics, deploy Prometheus as ECS service:
- Use ECS service discovery
- Configure Prometheus to scrape ECS tasks
- Store metrics in CloudWatch or external storage