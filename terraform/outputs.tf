output "default_vpc_id" {
  description = "ID of the existing default VPC"
  value       = data.aws_vpc.default.id
}

output "public_subnet_id" {
  description = "ID of the public subnet for the web server"
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "ID of the private subnet for the MongoDB server"
  value       = aws_subnet.private.id
}

output "application_public_ip" {
  description = "Public IP address of the web/application server"
  value       = aws_instance.web_server.public_ip
}

output "application_instance_id" {
  description = "EC2 instance ID of the web/application server"
  value       = aws_instance.web_server.id
}

output "mongodb_private_ip" {
  description = "Private IP address of the MongoDB server"
  value       = aws_instance.db_server.private_ip
}

output "mongodb_instance_id" {
  description = "EC2 instance ID of the MongoDB server"
  value       = aws_instance.db_server.id
}
