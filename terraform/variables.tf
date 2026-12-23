variable "lambda_role_name" {
  description = "IAM execution role name for contact message Lambda"
  type        = string
  default     = "contact-message-lambda-execution-role"
}

variable "lambda_function_name" {
  type    = string
  default = "delete-contact-message"
}

variable "mongodb_uri" {
  type      = string
  sensitive = true
}

variable "mongodb_db" {
  type    = string
  default = "myservices"
}

variable "ec2_instance_role_name" {
  description = "Name of the existing EC2 instance role used by the Node backend"
  type        = string
}