# environment variables
region       = "eu-west-1"
project_name = "django-api"
account_id = "767398086791"
aws_profile    = "serverless-admin"
environment  = "uat"


# vpc variables
vpc_cidr                     = "10.0.0.0/16"
public_subnet_az1_cidr       = "10.0.0.0/24"
public_subnet_az2_cidr       = "10.0.1.0/24"
private_app_subnet_az1_cidr  = "10.0.2.0/24"
private_app_subnet_az2_cidr  = "10.0.3.0/24"
private_data_subnet_az1_cidr = "10.0.4.0/24"
private_data_subnet_az2_cidr = "10.0.5.0/24"


# git_username          = ""
# git_access_token      = ""

public_hosted_zone_id = "Z0730623BG5LVOTGPMU3" # effiecancode.buzz


db_name               = "postgres"
db_port               = 5432
db_user               = "postgres"
db_password           = "postgres"


domain_name = "effiecancode.buzz"
alternative_names = "api.effiecancode.buzz"

# RDS additional variables
multi_az_deployment = false
database_instance_identifier = "django-api-uat-db"
database_instance_class = "db.t3.micro"
publicly_accessible = false

# ECR variables
ecr_registry = "767398086791.dkr.ecr.eu-west-1.amazonaws.com"

# ECS variables
architecture = "X86_64"
image_name1 = "reader-service"
image_name2 = "writer-service"

image_tag = "latest"

# Route53 variables
record_name = "api"

# CloudFront variables
enable_cloudfront = true

# WAF variables
enable_waf = true

# CloudWatch variables
enable_cloudwatch = true

# CloudTrail variables
enable_cloudtrail = true

# S3 variables
enable_vpc_flow_logs = true
