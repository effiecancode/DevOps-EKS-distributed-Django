# Enterprise ECS Monitoring Strategy

> **Comprehensive monitoring architecture** combining AWS native services with Prometheus/Grafana stack for enterprise-grade observability and alerting.

## Monitoring Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                           Monitoring & Observability Stack                     │
├─────────────────────────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────────────────┐  │
│  │   CloudWatch    │    │   Prometheus    │    │        Grafana              │  │
│  │   (AWS Native)  │    │   (Custom)      │    │    (Visualization)          │  │
│  │                 │    │                 │    │                             │  │
│  │ • ECS Metrics   │    │ • App Metrics   │    │ • Custom Dashboards         │  │
│  │ • ALB Metrics   │    │ • JVM Metrics   │    │ • Multi-source Data         │  │
│  │ • RDS Metrics   │    │ • Business KPIs │    │ • Alerting Rules            │  │
│  │ • VPC Flow Logs │    │ • SLI/SLO       │    │ • Team Collaboration        │  │
│  └─────────────────┘    └─────────────────┘    └─────────────────────────────┘  │
│           │                       │                           │                  │
│           └───────────────────────┼───────────────────────────┘                  │
│                                   │                                              │
│  ┌─────────────────────────────────┼─────────────────────────────────────────┐  │
│  │                    Ansible Automation Layer                               │  │
│  │                                 │                                         │  │
│  │ • Prometheus Deployment         │ • Configuration Management              │  │
│  │ • Grafana Setup                 │ • Service Discovery                     │  │
│  │ • Alert Manager Config          │ • Security Hardening                   │  │
│  │ • Dashboard Provisioning        │ • Backup & Recovery                     │  │
│  └─────────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────────┘
```

## Implementation Strategy

### Phase 1: AWS Native Foundation (Current)
**Status**: **Implemented via Terraform**

#### CloudWatch Integration
```hcl
# From cloudwatch-ecs.tf module
resource "aws_cloudwatch_metric_alarm" "ecs_cpu_utilization" {
  alarm_name          = "${var.project_name}-${var.environment}-ecs-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors ECS CPU utilization"
  alarm_actions       = [aws_sns_topic.alerts.arn]
}
```

#### Current Metrics Coverage
| Service | Metrics | Alarms | Retention |
|---------|---------|--------|-----------|
| **ECS Services** | CPU, Memory, Task Count |  | 30 days |
| **Application Load Balancer** | Request Count, Response Time, 4xx/5xx |  | 30 days |
| **RDS PostgreSQL** | CPU, Memory, Connections, IOPS |  | 30 days |
| **VPC Flow Logs** | Network Traffic, Security Events |  | 90 days |
| **CloudTrail** | API Calls, Security Audit |  | 365 days |

### Phase 2: Prometheus Stack Deployment
**Status**:  **Ready for Implementation**

#### Terraform Module: `prometheus.tf`
```hcl
# ECS Task Definition for Prometheus
resource "aws_ecs_task_definition" "prometheus" {
  family                   = "${var.project_name}-${var.environment}-prometheus"
  execution_role_arn       = aws_iam_role.prometheus_execution_role.arn
  task_role_arn           = aws_iam_role.prometheus_task_role.arn
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 1024
  memory                   = 2048

  container_definitions = jsonencode([
    {
      name      = "prometheus"
      image     = "prom/prometheus:v2.45.0"
      essential = true

      portMappings = [
        {
          containerPort = 9090
          protocol      = "tcp"
        }
      ]

      mountPoints = [
        {
          sourceVolume  = "prometheus-config"
          containerPath = "/etc/prometheus"
          readOnly      = true
        }
      ]

      environment = [
        {
          name  = "AWS_REGION"
          value = var.region
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.prometheus.name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "prometheus"
        }
      }
    }
  ])

  volume {
    name = "prometheus-config"
    efs_volume_configuration {
      file_system_id = aws_efs_file_system.prometheus_config.id
      root_directory = "/"
    }
  }
}

# ECS Service for Prometheus
resource "aws_ecs_service" "prometheus" {
  name            = "${var.project_name}-${var.environment}-prometheus"
  cluster         = aws_ecs_cluster.ecs_cluster.id
  task_definition = aws_ecs_task_definition.prometheus.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.private_app_subnet_az1.id]
    security_groups  = [aws_security_group.prometheus.id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = aws_service_discovery_service.prometheus.arn
  }
}
```

#### Prometheus Configuration
```yaml
# prometheus.yml (managed by Ansible)
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  - "alert_rules.yml"
  - "recording_rules.yml"

alerting:
  alertmanagers:
    - static_configs:
        - targets:
          - alertmanager:9093

scrape_configs:
  # ECS Service Discovery
  - job_name: 'ecs-reader-service'
    ec2_sd_configs:
      - region: us-east-1
        port: 8000
        filters:
          - name: tag:aws:ecs:service-name
            values: ['*reader*']
    relabel_configs:
      - source_labels: [__meta_ec2_tag_Name]
        target_label: instance
      - source_labels: [__meta_ec2_tag_Environment]
        target_label: environment

  - job_name: 'ecs-writer-service'
    ec2_sd_configs:
      - region: us-east-1
        port: 8000
        filters:
          - name: tag:aws:ecs:service-name
            values: ['*writer*']

  # Application Metrics
  - job_name: 'django-metrics'
    static_configs:
      - targets: ['reader-service:8000', 'writer-service:8000']
    metrics_path: '/metrics'
    scrape_interval: 30s

  # Infrastructure Metrics
  - job_name: 'node-exporter'
    ec2_sd_configs:
      - region: us-east-1
        port: 9100
```

### Phase 3: Ansible Automation
**Status**: **Implementation Plan**

#### Ansible Project Structure
```
ansible/
├── 📁 inventories/
│   ├── 📁 production/
│   │   ├── 📄 hosts.yml              # Dynamic ECS inventory
│   │   └── 📄 group_vars/
│   └── 📁 staging/
├── 📁 playbooks/
│   ├── 📄 prometheus-deploy.yml      # Prometheus deployment
│   ├── 📄 grafana-setup.yml          # Grafana configuration
│   ├── 📄 monitoring-stack.yml       # Complete stack deployment
│   └── 📄 security-hardening.yml     # Security configurations
├── 📁 roles/
│   ├── 📁 prometheus/
│   │   ├── 📁 tasks/
│   │   ├── 📁 templates/
│   │   ├── 📁 files/
│   │   └── 📁 vars/
│   ├── 📁 grafana/
│   ├── 📁 alertmanager/
│   └── 📁 node-exporter/
├── 📁 group_vars/
├── 📁 host_vars/
└── 📄 ansible.cfg
```

#### Key Ansible Playbooks

##### 1. Prometheus Deployment (`prometheus-deploy.yml`)
```yaml
---
- name: Deploy Prometheus Monitoring Stack
  hosts: localhost
  gather_facts: false
  vars:
    prometheus_version: "2.45.0"
    grafana_version: "10.0.0"
    environment: "{{ env | default('uat') }}"

  tasks:
    - name: Create EFS for Prometheus configuration
      amazon.aws.efs:
        name: "{{ project_name }}-{{ environment }}-prometheus-config"
        region: "{{ aws_region }}"
        targets:
          - subnet_id: "{{ private_app_subnet_az1_id }}"
            security_groups:
              - "{{ efs_security_group_id }}"
        state: present
      register: efs_result

    - name: Deploy Prometheus configuration
      template:
        src: prometheus.yml.j2
        dest: /tmp/prometheus.yml
      delegate_to: localhost

    - name: Upload Prometheus config to EFS
      shell: |
        sudo mount -t efs {{ efs_result.efs.file_system_id }}:/ /mnt/efs
        sudo cp /tmp/prometheus.yml /mnt/efs/
        sudo cp {{ playbook_dir }}/files/alert_rules.yml /mnt/efs/
        sudo umount /mnt/efs

    - name: Update ECS task definition
      amazon.aws.ecs_taskdefinition:
        family: "{{ project_name }}-{{ environment }}-prometheus"
        containers:
          - name: prometheus
            image: "prom/prometheus:v{{ prometheus_version }}"
            memory: 2048
            cpu: 1024
            essential: true
            portMappings:
              - containerPort: 9090
                protocol: tcp
            mountPoints:
              - sourceVolume: prometheus-config
                containerPath: /etc/prometheus
                readOnly: true
        volumes:
          - name: prometheus-config
            efsVolumeConfiguration:
              fileSystemId: "{{ efs_result.efs.file_system_id }}"
        state: present
      register: task_definition

    - name: Update ECS service
      amazon.aws.ecs_service:
        name: "{{ project_name }}-{{ environment }}-prometheus"
        cluster: "{{ ecs_cluster_name }}"
        task_definition: "{{ task_definition.taskdefinition.taskDefinitionArn }}"
        desired_count: 1
        state: present
```

##### 2. Grafana Setup (`grafana-setup.yml`)
```yaml
---
- name: Configure Grafana Dashboards and Data Sources
  hosts: localhost
  vars:
    grafana_admin_password: "{{ vault_grafana_password }}"
    prometheus_url: "http://prometheus.{{ project_name }}-{{ environment }}.local:9090"

  tasks:
    - name: Create Grafana data source
      grafana_datasource:
        name: "Prometheus"
        grafana_url: "{{ grafana_url }}"
        grafana_user: admin
        grafana_password: "{{ grafana_admin_password }}"
        ds_type: prometheus
        ds_url: "{{ prometheus_url }}"
        access: proxy
        is_default: true

    - name: Import ECS monitoring dashboard
      grafana_dashboard:
        grafana_url: "{{ grafana_url }}"
        grafana_user: admin
        grafana_password: "{{ grafana_admin_password }}"
        state: present
        commit_message: "Updated ECS monitoring dashboard"
        overwrite: true
        path: "{{ playbook_dir }}/files/dashboards/ecs-monitoring.json"

    - name: Import application metrics dashboard
      grafana_dashboard:
        grafana_url: "{{ grafana_url }}"
        grafana_user: admin
        grafana_password: "{{ grafana_admin_password }}"
        state: present
        path: "{{ playbook_dir }}/files/dashboards/django-metrics.json"
```

##### 3. Complete Monitoring Stack (`monitoring-stack.yml`)
```yaml
---
- name: Deploy Complete Monitoring Stack
  hosts: localhost
  gather_facts: false

  pre_tasks:
    - name: Validate Terraform outputs
      shell: |
        cd {{ terraform_dir }}/envs/{{ environment }}
        terraform output -json
      register: tf_outputs

    - name: Set infrastructure variables
      set_fact:
        ecs_cluster_name: "{{ (tf_outputs.stdout | from_json).ecs_cluster_name.value }}"
        vpc_id: "{{ (tf_outputs.stdout | from_json).vpc_id.value }}"
        private_subnets: "{{ (tf_outputs.stdout | from_json).private_app_subnet_ids.value }}"

  roles:
    - role: prometheus
      vars:
        prometheus_retention: "30d"
        prometheus_storage_size: "50Gi"

    - role: grafana
      vars:
        grafana_security:
          admin_user: admin
          admin_password: "{{ vault_grafana_password }}"

    - role: alertmanager
      vars:
        alertmanager_config:
          global:
            smtp_smarthost: "{{ smtp_server }}:587"
            smtp_from: "alerts@{{ domain_name }}"
          route:
            group_by: ['alertname']
            group_wait: 10s
            group_interval: 10s
            repeat_interval: 1h
            receiver: 'web.hook'
          receivers:
            - name: 'web.hook'
              email_configs:
                - to: "{{ alert_email }}"
                  subject: "[{{ environment | upper }}] Alert: {{ '{{ .GroupLabels.alertname }}' }}"

  post_tasks:
    - name: Verify monitoring stack health
      uri:
        url: "{{ item }}"
        method: GET
        status_code: 200
      loop:
        - "http://prometheus.{{ project_name }}-{{ environment }}.local:9090/-/healthy"
        - "http://grafana.{{ project_name }}-{{ environment }}.local:3000/api/health"
        - "http://alertmanager.{{ project_name }}-{{ environment }}.local:9093/-/healthy"
```

## Deployment Commands

### Quick Start
```bash
# Deploy complete monitoring stack
cd ansible
ansible-playbook -i inventories/production playbooks/monitoring-stack.yml \
  -e environment=uat \
  -e project_name=django-microservices \
  --vault-password-file .vault_pass
```

### Individual Components
```bash
# Deploy only Prometheus
ansible-playbook playbooks/prometheus-deploy.yml -e environment=uat

# Configure Grafana dashboards
ansible-playbook playbooks/grafana-setup.yml -e environment=uat

# Security hardening
ansible-playbook playbooks/security-hardening.yml -e environment=uat
```

### Environment-Specific Deployment
```bash
# Production deployment with additional security
ansible-playbook -i inventories/production playbooks/monitoring-stack.yml \
  -e environment=prod \
  -e enable_ssl=true \
  -e backup_enabled=true \
  --vault-password-file .vault_pass
```

## Custom Metrics & SLIs

### Application Metrics (Django)
```python
# metrics.py - Custom Django metrics
from prometheus_client import Counter, Histogram, Gauge
from django.conf import settings

# Business Metrics
book_operations = Counter(
    'django_book_operations_total',
    'Total book operations',
    ['operation', 'service', 'status']
)

request_duration = Histogram(
    'django_request_duration_seconds',
    'Request duration in seconds',
    ['method', 'endpoint', 'status']
)

active_connections = Gauge(
    'django_db_connections_active',
    'Active database connections'
)

# SLI Metrics
sli_availability = Gauge(
    'sli_service_availability',
    'Service availability SLI',
    ['service']
)

sli_latency_p99 = Gauge(
    'sli_request_latency_p99_seconds',
    'Request latency 99th percentile SLI',
    ['service']
)
```

### SLO Definitions
```yaml
# slo-definitions.yml
slos:
  reader_service:
    availability:
      target: 99.9%
      measurement_window: 30d
    latency:
      target: 95% < 200ms
      measurement_window: 30d

  writer_service:
    availability:
      target: 99.5%
      measurement_window: 30d
    latency:
      target: 95% < 500ms
      measurement_window: 30d
```

## Advanced Alerting Rules

### Prometheus Alert Rules
```yaml
# alert_rules.yml
groups:
  - name: ecs.rules
    rules:
      - alert: ECSServiceDown
        expr: up{job=~"ecs-.*"} == 0
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "ECS service {{ $labels.job }} is down"

      - alert: HighErrorRate
        expr: |
          (
            rate(django_request_exceptions_total[5m]) /
            rate(django_requests_total[5m])
          ) > 0.05
        for: 2m
        labels:
          severity: warning
        annotations:
          summary: "High error rate on {{ $labels.service }}"

      - alert: SLOLatencyBreach
        expr: |
          histogram_quantile(0.95,
            rate(django_request_duration_seconds_bucket[5m])
          ) > 0.2
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "SLO latency breach: 95th percentile > 200ms"

      - alert: DatabaseConnectionsHigh
        expr: django_db_connections_active > 80
        for: 3m
        labels:
          severity: warning
        annotations:
          summary: "High database connection count: {{ $value }}"
```

## Benefits of This Implementation

### **Operational Excellence**
- **Unified Monitoring**: Single pane of glass for all metrics
- **Automated Deployment**: Infrastructure as Code + Configuration as Code
- **Scalable Architecture**: Handles growth from startup to enterprise
- **Cost Optimization**: Efficient resource utilization monitoring

### **Reliability & Performance**
- **SLI/SLO Tracking**: Measure what matters to users
- **Predictive Alerting**: Prevent issues before they impact users
- **Capacity Planning**: Data-driven scaling decisions
- **Root Cause Analysis**: Comprehensive correlation across services

### **Security & Compliance**
- **Audit Trail**: Complete monitoring of monitoring systems
- **Secure Configuration**: Ansible-managed security hardening
- **Access Control**: Role-based access to monitoring data
- **Data Retention**: Compliant log and metric retention policies

This monitoring strategy provides enterprise-grade observability while maintaining the flexibility to adapt to changing requirements and scale with your infrastructure growth.