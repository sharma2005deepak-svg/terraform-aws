output "instance_id" {
  description = "Created EC2 instance ID."
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IPv4 address."
  value       = aws_instance.web.public_ip
}

output "website_url" {
  description = "Open this URL after the instance user-data finishes."
  value       = "http://${aws_instance.web.public_ip}"
}
