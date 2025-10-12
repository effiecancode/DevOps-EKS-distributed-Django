### outputs needed to create ecr repository
# export the image names
output "image_name1" {
  value = var.image_name1
}

### outputs needed to build docker image
# domain name
output "domain_name" {
  value = join("", [var.record_name, ".", var.domain_name])
}

# rds endpoint
output "rds_endpoint" {
  value = aws_db_instance.database_instance.endpoint
}

# export the image tag
output "image_tag" {
  value = var.image_tag
}

### outputs needed to create self-hosted aws ec2 runner
# private data subnet az1 id
output "private_data_subnet_az1_id" {
  value = aws_subnet.private_data_subnet_az1.id
}

### outputs needed to create a new revision for the ecs task definition
# task definition name
output "task_definition_name" {
  value = "${var.project_name}-${var.environment}-td"
}

### outputs needed to restart the ecs service
# ecs cluster name
output "ecs_cluster_name" {
  value = "${var.project_name}-${var.environment}-cluster"
}

# ecs service name
output "ecs_service_name" {
  value = "${var.project_name}-${var.environment}-service"
}

# website url
output "website_url" {
  value = join("", ["https://", var.record_name, ".", var.domain_name])
}

# alb dns name
output "alb_dns_name" {
  value = aws_lb.application_load_balancer.dns_name
}

# ecr repository urls
output "ecr_repository_reader_url" {
  value = aws_ecr_repository.ecr_repository_reader.repository_url
}

output "ecr_repository_writer_url" {
  value = aws_ecr_repository.ecr_repository_writer.repository_url
}

# backward compatibility - points to reader repository
output "ecr_repository_url" {
  value = aws_ecr_repository.ecr_repository_reader.repository_url
}

# cloudfront distribution id
output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.main.id
}

# cloudfront domain name
output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.main.domain_name
}

# waf web acl arn
output "waf_web_acl_arn" {
  value = aws_wafv2_web_acl.main.arn
}

# cloudwatch log group name
output "cloudwatch_log_group_name" {
  value = aws_cloudwatch_log_group.ecs_log_group.name
}

# cloudtrail arn
output "cloudtrail_arn" {
  value = aws_cloudtrail.main.arn
}

# vpc flow logs bucket name
output "vpc_flow_logs_bucket_name" {
  value = aws_s3_bucket.vpc_flow_logs_bucket.bucket
}

# vpc flow log id
output "vpc_flow_log_id" {
  value = aws_flow_log.vpc_flow_log.id
}
