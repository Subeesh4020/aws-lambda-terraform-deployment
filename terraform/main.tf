resource "aws_iam_role" "lambda_execution_role" {
  name = var.lambda_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "lambda.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role = aws_iam_role.lambda_execution_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../build"
  output_path = "${path.module}/../lambda-deployment.zip"
}

# --- Lambda function ---
resource "aws_lambda_function" "delete_contact_message" {
  function_name    = var.lambda_function_name
  role             = aws_iam_role.lambda_execution_role.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  timeout          = 10
  memory_size      = 256

  environment {
    variables = {
      MONGODB_URI  = var.mongodb_uri
      MONGODB_DB   = var.mongodb_db
    }
  }
}

# Policy that lets the EC2 role invoke ONLY this Lambda
resource "aws_iam_policy" "ec2_invoke_delete_lambda" {
  name        = "ec2-invoke-delete-message-lambda"
  description = "Allow EC2 Node backend to invoke delete-contact-message Lambda"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "lambda:InvokeFunction"
        Resource = aws_lambda_function.delete_contact_message.arn
      }
    ]
  })
}

resource "aws_iam_role" "ec2_backend_role" {
  name = var.ec2_instance_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_invoke_delete_lambda" {
  role       = aws_iam_role.ec2_backend_role.name
  policy_arn = aws_iam_policy.ec2_invoke_delete_lambda.arn
}

resource "aws_iam_instance_profile" "ec2_backend_profile" {
  name = var.ec2_instance_role_name
  role = aws_iam_role.ec2_backend_role.name
}