param(
    [Parameter(Mandatory = $true)]
    [string]$Region,

    [Parameter(Mandatory = $true)]
    [string]$InstanceId,

    [Parameter(Mandatory = $true)]
    [string]$Email,

    [string]$TopicName = "ec2-cpu-alert-topic",
    [string]$AlarmName = "ec2-cpu-high-80-5min"
)

$ErrorActionPreference = "Stop"

Write-Host "Creating SNS topic: $TopicName"
$TopicArn = aws sns create-topic `
    --name $TopicName `
    --region $Region `
    --query "TopicArn" `
    --output text

Write-Host "Topic ARN: $TopicArn"

Write-Host "Creating email subscription for: $Email"
aws sns subscribe `
    --topic-arn $TopicArn `
    --protocol email `
    --notification-endpoint $Email `
    --region $Region | Out-Host

Write-Host "Creating CloudWatch alarm: $AlarmName"
aws cloudwatch put-metric-alarm `
    --alarm-name $AlarmName `
    --alarm-description "Alarm when EC2 CPUUtilization is greater than 80 percent for 5 minutes" `
    --namespace "AWS/EC2" `
    --metric-name "CPUUtilization" `
    --dimensions "Name=InstanceId,Value=$InstanceId" `
    --statistic "Average" `
    --period 300 `
    --evaluation-periods 1 `
    --datapoints-to-alarm 1 `
    --threshold 80 `
    --comparison-operator "GreaterThanThreshold" `
    --treat-missing-data "notBreaching" `
    --alarm-actions $TopicArn `
    --ok-actions $TopicArn `
    --region $Region

Write-Host ""
Write-Host "Done."
Write-Host "Next steps:"
Write-Host "1. Open your mailbox: $Email"
Write-Host "2. Confirm the AWS SNS subscription."
Write-Host "3. Run CPU stress test on EC2 and wait 5-10 minutes for the alarm."
Write-Host ""
Write-Host "Useful values:"
Write-Host "TopicArn=$TopicArn"
Write-Host "AlarmName=$AlarmName"
