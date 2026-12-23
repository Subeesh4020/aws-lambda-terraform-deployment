output "lambda_execution_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = aws_iam_role.lambda_execution_role.arn
}

output "lambda_function_arn" {
  description = "ARN of the delete contact message Lambda function"
  value       = aws_lambda_function.delete_contact_message.arn
}