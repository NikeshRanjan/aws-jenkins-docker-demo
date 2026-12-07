
output "ec2_public_ip" {
  description = "Jenkins server public IP"
  value       = aws_instance.jenkins_server.public_ip
}

output "jenkins_url" {
  value = "http://${aws_instance.jenkins_server.public_ip}:8080"
}

output "application_url" {
  value = "http://${aws_instance.jenkins_server.public_ip}"
}

output "ecr_repository_url" {
  value = aws_ecr_repository.app_repo.repository_url
}

output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}
