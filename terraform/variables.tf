variable "aws_region" {
  description = "AWS region where the EC2 instance is running."
  type        = string
}

variable "instance_id" {
  description = "Target EC2 instance ID."
  type        = string
}

variable "email" {
  description = "Email address that receives SNS notifications."
  type        = string
}

variable "topic_name" {
  description = "SNS topic name."
  type        = string
  default     = "ec2-cpu-alert-topic"
}

variable "alarm_name" {
  description = "CloudWatch alarm name."
  type        = string
  default     = "ec2-cpu-high-80-5min"
}
