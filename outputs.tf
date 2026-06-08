output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "web_server_public_ip" {
  description = "Public IP address of the Web Server"
  value       = aws_instance.web.public_ip
}

output "web_server_public_dns" {
  description = "Public DNS name of the Web Server"
  value       = aws_instance.web.public_dns
}

output "rds_endpoint" {
  description = "Connection endpoint for the RDS MySQL database"
  value       = aws_db_instance.mysql.endpoint
}

output "s3_bucket_name" {
  description = "Name of the static assets S3 bucket"
  value       = aws_s3_bucket.assets.id
}
