data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-arm64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  owners = ["099720109477"] # Canonical
}

resource "aws_launch_template" "lt" {
  name_prefix = "${var.project_name}-lt"
  image_id    = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  iam_instance_profile {
    name = var.iami_instance_profile_name
  }
  network_interfaces {
    security_groups = [var.ec2_sg_id]
    # subnet_id       = var.subnet_id[0] # Use the first subnet for the launch template
    associate_public_ip_address = true
  }
  user_data = base64encode(templatefile("${path.module}/user-data.sh", {
    project_name = var.project_name
    secret_id    = var.secret_id
    region         = var.region
    backend_image_uri = var.backend_image_uri
    frontend_image_uri = var.frontend_image_uri
    }))
    
    lifecycle {
    create_before_destroy = true
    }
}

resource "aws_autoscaling_group" "asg" {
  name                      = "${var.project_name}-asg"
  max_size                  = var.max_size
  min_size                  = var.min_size
  desired_capacity          = var.desired_capacity
  launch_template {
    id      = aws_launch_template.lt.id
    version = "$Latest"
  }
  vpc_zone_identifier       = var.subnet_id
  target_group_arns         = [var.target_group_arn, var.backed_target_group_arn]
  health_check_type         = "EC2"
  health_check_grace_period = 300

  tag {
    key                 = "Name"
    value               = "${var.project_name}-instance"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_policy" "scale_out" {
    count = var.enable_auto_scaling ? 1 : 0
    name                   = "${var.project_name}-scale-out"
    autoscaling_group_name = aws_autoscaling_group.asg.name
    adjustment_type        = "ChangeInCapacity"
    scaling_adjustment     = 1
    cooldown               = 300
}

resource "aws_cloudwatch_metric_alarm" "cpu_high" {
    count = var.enable_auto_scaling ? 1 : 0
    alarm_name          = "${var.project_name}-cpu-high"
    comparison_operator = "GreaterThanThreshold"
    evaluation_periods  = 2
    metric_name         = "CPUUtilization"
    namespace           = "AWS/EC2"
    period              = 120
    statistic           = "Average"
    threshold           = 70
    alarm_actions       = [aws_autoscaling_policy.scale_out.arn]
    alarm_description   = "Alarm to trigger scale out when CPU utilization is high"
    dimensions = {
        AutoScalingGroupName = aws_autoscaling_group.asg.name
    }
}
