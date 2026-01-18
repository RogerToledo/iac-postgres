output "db_server_private_ip" {
    description = "The private IP address of the Postgres server"
    value       = aws_instance.postgres_server.private_ip
}

output "app_server_public_ip" {
    description = "The public IP address of the App server"
    value       = aws_instance.app_server.public_ip
}

output "ecr_repository_url" {
  value = aws_ecr_repository.app_repo.repository_url
}