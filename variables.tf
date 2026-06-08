variable "aws_region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "The name of the project"
  type        = string
}

variable "environment" {
  description = "The deployment environment (e.g. dev, staging, prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability zones to deploy subnets in"
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type for the Web Server"
  type        = string
  default     = "t3.micro"
}

variable "admin_ssh_cidr" {
  description = "The CIDR block allowed to SSH into the web server"
  type        = string
}

variable "db_name" {
  description = "The database name for RDS MySQL"
  type        = string
}

variable "db_username" {
  description = "The master username for RDS MySQL"
  type        = string
}

variable "db_password" {
  description = "The master password for RDS MySQL"
  type        = string
  sensitive   = true
}

variable "s3_bucket_name_prefix" {
  description = "Prefix for the static assets S3 bucket"
  type        = string
}

variable "tags" {
  description = "A map of tags to apply to resources"
  type        = map(string)
}

variable "ami_id" {
  description = "The AMI ID to use for the EC2 Web Server"
  type        = string
}
