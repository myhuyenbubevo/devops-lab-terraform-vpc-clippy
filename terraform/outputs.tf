# TODO 6: outputs
#   url        = http://<public ip of the server>/
#   subnet_ids = the ids of the two public subnets

output "url" {
  description = "URL of the Clippy web application"
  value       = "http://${aws_instance.clippy.public_ip}/"
}

output "subnet_ids" {
  description = "IDs of the two public subnets"
  value       = aws_subnet.public[*].id
}

