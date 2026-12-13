output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnets" {
  description = "Public subnet IDs keyed by Availability Zone"
  value       = { for az, subnet in aws_subnet.public : az => subnet.id }
}

output "private_subnets" {
  description = "Private subnet IDs keyed by Availability Zone"
  value       = { for az, subnet in aws_subnet.private : az => subnet.id }
}

output "internet_gateway_id" {
  description = "Internet gateway ID"
  value       = aws_internet_gateway.main.id
}

output "nat_gateway_id" {
  description = "NAT gateway ID, or null when NAT is disabled"
  value       = try(aws_nat_gateway.main[0].id, null)
}

output "public_route_table_id" {
  description = "Public route table ID"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "Private route table ID"
  value       = aws_route_table.private.id
}

output "flow_logs_bucket" {
  description = "S3 bucket that stores VPC flow logs"
  value       = aws_s3_bucket.flow_logs.id
}
