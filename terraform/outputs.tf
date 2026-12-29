output "instance_id" {
  value = aws_instance.node.id
}

output "app_url" {
  value = "http://${aws_instance.node.public_ip}"
}

output "deploy_role_arn" {
  value = aws_iam_role.deploy.arn
}
