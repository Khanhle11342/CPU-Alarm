# CPU Alarm -> Email Alert via SNS

Lab nay tao canh bao email khi CPU cua EC2 vuot 80% trong 5 phut bang Amazon SNS va CloudWatch Alarm.

## File chinh

- [evidence.md](evidence.md): huong dan tung buoc, command test CPU, va checklist screenshot.
- [scripts/create-sns-cpu-alarm.ps1](scripts/create-sns-cpu-alarm.ps1): tao SNS Topic, Email Subscription va CloudWatch Alarm bang AWS CLI.
- [scripts/test-cpu-high-linux.sh](scripts/test-cpu-high-linux.sh): script tao CPU cao tren EC2 Linux.
- [terraform](terraform): Terraform tao SNS Topic, Email Subscription va CloudWatch Alarm.

## Cach nhanh nhat bang AWS CLI

```powershell
.\scripts\create-sns-cpu-alarm.ps1 `
  -Region "ap-southeast-2" `
  -InstanceId "i-075cdde2fa2a22fbc" `
  -Email "khanhle11342@gmail.com"
```

Sau do mo email va bam **Confirm subscription**.

## Cach Terraform

```powershell
Copy-Item .\terraform\terraform.tfvars.example .\terraform\terraform.tfvars
notepad .\terraform\terraform.tfvars
cd terraform
terraform init
terraform plan
terraform apply
```

## Test

SSH vao EC2 va chay:

```bash
chmod +x test-cpu-high-linux.sh
./test-cpu-high-linux.sh 600 2
```

Hoac dung truc tiep:

```bash
yes > /dev/null &
yes > /dev/null &
```

Dung test:

```bash
pkill yes
```
