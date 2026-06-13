output "sns_topic_arn" {
  value       = aws_sns_topic.ec2_cpu_alert.arn
  description = "SNS topic ARN."
}

output "subscription_status_note" {
  value       = "Open your email inbox and confirm the SNS subscription before testing the alarm."
  description = "Manual confirmation reminder."
}

output "cloudwatch_alarm_name" {
  value       = aws_cloudwatch_metric_alarm.ec2_cpu_high.alarm_name
  description = "CloudWatch alarm name."
}
