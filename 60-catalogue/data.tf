##############################################
# FETCH LATEST RHEL-9 AMI FROM SPECIFIC OWNER
##############################################
data "aws_ami" "joindevops" {
  most_recent = true
  owners      = ["973714476881"]

  filter {
    name   = "name"
    values = ["Redhat-9-DevOps-Practice"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
##############################################
# FETCH NETWORK AND SECURITY INFO FROM SSM PARAMETER STORE
##############################################


# Fetch private subnet IDs
data "aws_ssm_parameter" "private_subnet_ids" {
  name = "/${var.project_name}/${var.environment}/private_subnet_ids"
}

# Fetch Security Group ID for Catalogue component
data "aws_ssm_parameter" "catalogue_sg_id" {
  name = "/${var.project_name}/${var.environment}/catalogue_sg_id"
}

# Fetch VPC ID used for the project
data "aws_ssm_parameter" "vpc_id" {
  name = "/${var.project_name}/${var.environment}/vpc_id"
}


# Fetch Backend ALB Listener ARN (used for attaching target groups)
data "aws_ssm_parameter" "backend_alb_listener_arn" {
  name = "/${var.project_name}/${var.environment}/backend_alb_listener_arn"
}

##############################################
# SUMMARY
##############################################
# This data block setup does the following:
# - Dynamically fetches the latest custom AMI for EC2 instances.
# - Retrieves network and security configuration values from AWS SSM Parameter Store.
# - Keeps the Terraform code modular and environment-agnostic (e.g., dev, prod).
# - Avoids hardcoding IDs or AMIs, allowing safe and consistent deployments.
