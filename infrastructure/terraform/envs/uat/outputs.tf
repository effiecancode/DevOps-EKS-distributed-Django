output "website_url" {
  description = "The URL of the deployed application"
  value       = module.django_infrastructure.website_url
}

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = module.django_infrastructure.rds_endpoint
  sensitive   = true
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS name"
  value       = module.django_infrastructure.alb_dns_name
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.django_infrastructure.ecs_cluster_name
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = module.django_infrastructure.ecs_service_name
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = module.django_infrastructure.cloudfront_distribution_id
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = module.django_infrastructure.cloudfront_domain_name
}

output "waf_web_acl_arn" {
  description = "WAF Web ACL ARN"
  value       = module.django_infrastructure.waf_web_acl_arn
}

output "cloudwatch_log_group_name" {
  description = "CloudWatch log group name"
  value       = module.django_infrastructure.cloudwatch_log_group_name
}

output "cloudtrail_arn" {
  description = "CloudTrail ARN"
  value       = module.django_infrastructure.cloudtrail_arn
}

output "vpc_flow_logs_bucket_name" {
  description = "VPC Flow Logs S3 bucket name"
  value       = module.django_infrastructure.vpc_flow_logs_bucket_name
}

output "vpc_flow_log_id" {
  description = "VPC Flow Log ID"
  value       = module.django_infrastructure.vpc_flow_log_id
}