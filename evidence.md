# Hands-On: CPU Alarm -> Email Alert via SNS

## Muc tieu

Tao he thong gui email canh bao khi CPU cua EC2 lon hon 80% trong 5 phut lien tiep bang Amazon SNS va CloudWatch Alarm.

## Thong tin can dien truoc khi lam

| Muc | Gia tri |
| --- | --- |
| AWS Region | `ap-southeast-2` |
| EC2 Instance ID | `i-075cdde2fa2a22fbc` |
| EC2 Name | `Test-Alarm` |
| Email nhan alert | `khanhle11342@gmail.com` |
| SNS Topic name | `ec2-cpu-alert-topic` |
| CloudWatch Alarm name | `ec2-cpu-high-80-5min` |
| SNS Topic ARN | `arn:aws:sns:ap-southeast-2:544011261607:ec2-cpu-alert-topic` |

## Ket qua da thuc hien

- AWS Account: `544011261607`
- IAM user thuc hien: `khanh`
- Region: `ap-southeast-2` / Asia Pacific (Sydney)
- SNS Topic da tao: `ec2-cpu-alert-topic`
- Email subscription: `khanhle11342@gmail.com`
- Subscription status: `Confirmed`
- EC2 dung de test: `Test-Alarm` / `i-075cdde2fa2a22fbc`
- Public IP: `13.210.20.44`
- CloudWatch Alarm: `ec2-cpu-high-80-5min`
- Alarm da chuyen sang `ALARM`: `2026-06-13 23:01:29 +07:00`
- Alarm da quay lai `OK`: `2026-06-13 23:04:29 +07:00`

> Luu y: Email subscription phai duoc confirm trong hop thu truoc khi SNS gui duoc alert.

## Cach 1: Lam bang AWS Console

### 1. Tao SNS Topic

1. Mo AWS Console.
2. Vao **Amazon SNS**.
3. Chon **Topics** -> **Create topic**.
4. Chon type: **Standard**.
5. Name: `ec2-cpu-alert-topic`.
6. Chon **Create topic**.

Screenshot can chup:

- [ ] SNS Topic vua tao: `ec2-cpu-alert-topic`

### 2. Tao Email Subscription

1. Trong SNS Topic `ec2-cpu-alert-topic`, chon tab **Subscriptions**.
2. Chon **Create subscription**.
3. Protocol: **Email**.
4. Endpoint: nhap email cua ban.
5. Chon **Create subscription**.
6. Mo hop thu email.
7. Tim email tu AWS Notifications voi tieu de dai loai: `AWS Notification - Subscription Confirmation`.
8. Bam **Confirm subscription**.
9. Quay lai SNS, refresh trang va kiem tra status la **Confirmed**.

Screenshot can chup:

- [ ] Email subscription co status `Confirmed`

### 3. Tao CloudWatch Alarm

1. Vao **CloudWatch**.
2. Chon **Alarms** -> **All alarms**.
3. Chon **Create alarm**.
4. Chon **Select metric**.
5. Chon **EC2** -> **Per-Instance Metrics**.
6. Tim instance dang chay theo `InstanceId`.
7. Chon metric **CPUUtilization**.
8. Chon **Select metric**.

### 4. Cau hinh Alarm Condition

Trong phan metric/condition:

1. Statistic: **Average**.
2. Period: **5 minutes**.
3. Threshold type: **Static**.
4. Condition: **Greater**.
5. Threshold value: `80`.
6. Additional configuration:
   - Datapoints to alarm: `1 out of 1`.
   - Missing data treatment: `Treat missing data as missing` hoac `notBreaching`.

Y nghia: Neu CPU trung binh > 80% trong 1 period 5 phut, alarm se chuyen sang state `ALARM`.

Screenshot can chup:

- [ ] CloudWatch Alarm config: metric `CPUUtilization`, threshold `> 80`, period `5 minutes`

### 5. Gan SNS Notification Action

1. Trong buoc **Configure actions**, o **Alarm state trigger**, chon **In alarm**.
2. Chon **Select an existing SNS topic**.
3. Chon topic `ec2-cpu-alert-topic`.
4. Neu muon nhan email khi CPU quay lai binh thuong:
   - Them notification cho state **OK**.
   - Chon cung SNS topic `ec2-cpu-alert-topic`.
5. Dat alarm name: `ec2-cpu-high-80-5min`.
6. Review lai cau hinh.
7. Chon **Create alarm**.

Screenshot can chup:

- [ ] Alarm actions co SNS topic `ec2-cpu-alert-topic`

### 6. Test CPU cao tren EC2

SSH vao EC2:

```bash
ssh -i your-key.pem ec2-user@<EC2_PUBLIC_IP>
```

Neu instance dung Amazon Linux/RHEL:

```bash
sudo yum install -y stress
stress --cpu 2 --timeout 600
```

Neu instance dung Ubuntu/Debian:

```bash
sudo apt update
sudo apt install -y stress
stress --cpu 2 --timeout 600
```

Neu khong cai duoc `stress`, dung lenh `yes`:

```bash
yes > /dev/null &
yes > /dev/null &
```

Kiem tra process:

```bash
top
```

Dung test `yes`:

```bash
pkill yes
```

Dung test `stress` neu can:

```bash
pkill stress
```

CloudWatch metric co the tre vai phut. Doi khoang 5-10 phut de alarm chuyen tu `OK` sang `ALARM`.

Screenshot can chup:

- [ ] Alarm chuyen sang state `ALARM`
- [ ] Email alert nhan duoc trong hop thu

### 7. Kiem tra Alarm quay lai OK

Sau khi dung lenh tao CPU cao, doi them 5-10 phut de CPU metric giam. Alarm se chuyen tu `ALARM` ve `OK` neu CPU khong con vuot 80%.

Screenshot can chup:

- [ ] Alarm quay lai state `OK`
- [ ] Email OK notification nhan duoc, neu da cau hinh OK action

## Command da chay trong lab nay

Tao SNS Topic, email subscription va CloudWatch Alarm:

```powershell
.\scripts\create-sns-cpu-alarm.ps1 `
  -Region "ap-southeast-2" `
  -InstanceId "i-075cdde2fa2a22fbc" `
  -Email "khanhle11342@gmail.com"
```

Kiem tra alarm:

```powershell
aws cloudwatch describe-alarms `
  --alarm-names "ec2-cpu-high-80-5min" `
  --region ap-southeast-2
```

Kiem tra subscription:

```powershell
aws sns list-subscriptions-by-topic `
  --topic-arn "arn:aws:sns:ap-southeast-2:544011261607:ec2-cpu-alert-topic" `
  --region ap-southeast-2
```

SSH vao EC2:

```powershell
ssh -i "$env:USERPROFILE\Downloads\Test-Alarm.pem" ubuntu@13.210.20.44
```

Chay CPU stress:

```bash
nohup stress --cpu 2 --timeout 600 > /tmp/cpu-alarm-stress.log 2>&1 &
pgrep -a stress
```

Dung CPU stress:

```bash
pkill stress
```

Ket qua luc alarm sang `ALARM`:

```text
State: ALARM
Reason: datapoint 98.0050664977834 was greater than threshold 80.0
Time: 2026-06-13 23:01:29 +07:00
```

Ket qua luc alarm quay lai `OK`:

```text
State: OK
Reason: datapoint 65.21047526755255 was not greater than threshold 80.0
Time: 2026-06-13 23:04:29 +07:00
```

## Cach 2: Lam bang AWS CLI

File script: [scripts/create-sns-cpu-alarm.ps1](scripts/create-sns-cpu-alarm.ps1)

Chay lenh sau tren PowerShell:

```powershell
.\scripts\create-sns-cpu-alarm.ps1 `
  -Region "ap-southeast-2" `
  -InstanceId "i-075cdde2fa2a22fbc" `
  -Email "khanhle11342@gmail.com"
```

Sau khi script tao subscription, mo email va bam **Confirm subscription**. Khi subscription da confirmed, alarm moi gui email duoc.

Kiem tra subscription:

```powershell
aws sns list-subscriptions-by-topic `
  --topic-arn "<TOPIC_ARN>" `
  --region "ap-southeast-2"
```

Kiem tra alarm:

```powershell
aws cloudwatch describe-alarms `
  --alarm-names "ec2-cpu-high-80-5min" `
  --region "ap-southeast-2"
```

## Cach 3: Lam bang Terraform

Thu muc Terraform: [terraform](terraform)

Tao file `terraform/terraform.tfvars`:

```hcl
aws_region  = "ap-southeast-2"
instance_id = "i-075cdde2fa2a22fbc"
email       = "khanhle11342@gmail.com"
```

Chay:

```powershell
cd terraform
terraform init
terraform plan
terraform apply
```

Sau khi apply, mo email va bam **Confirm subscription**.

Xoa tai nguyen sau lab neu khong can nua:

```powershell
terraform destroy
```

## Evidence Checklist

- [ ] Screenshot SNS Topic `ec2-cpu-alert-topic`
- [ ] Screenshot Email Subscription status `Confirmed`
- [ ] Screenshot CloudWatch Alarm config
- [ ] Screenshot Alarm state `ALARM`
- [ ] Screenshot email alert nhan duoc
- [ ] Screenshot Alarm state quay lai `OK`

## Ghi chu quan trong

- CloudWatch EC2 basic monitoring thu thap metric moi 5 phut. Neu instance bat detailed monitoring thi metric co the cap nhat nhanh hon, nhung alarm trong lab nay van dat period 5 phut.
- Neu khong nhan duoc email, hay kiem tra spam/junk va trang thai subscription trong SNS.
- Neu alarm khong chuyen sang `ALARM`, kiem tra lai instance ID, metric `CPUUtilization`, region, threshold va thoi gian test CPU.
