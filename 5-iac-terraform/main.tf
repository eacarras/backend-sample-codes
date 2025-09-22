terraform { required_providers { aws = { source = "hashicorp/aws", version = "~> 5.0" } } }
provider "aws" { region = var.region }
resource "aws_vpc" "main" { cidr_block = "10.0.0.0/16" }
resource "aws_subnet" "public_a" { vpc_id = aws_vpc.main.id cidr_block = "10.0.1.0/24" map_public_ip_on_launch = true }
resource "aws_internet_gateway" "igw" { vpc_id = aws_vpc.main.id }
resource "aws_ecs_cluster" "this" { name = "${var.app}-cluster" }
resource "aws_lb" "api" { name = "${var.app}-alb" internal = false load_balancer_type = "application" subnets = [aws_subnet.public_a.id] }
resource "aws_lb_target_group" "api" { name = "${var.app}-tg" port = 3000 protocol = "HTTP" vpc_id = aws_vpc.main.id health_check { path = "/healthz" } }
resource "aws_lb_listener" "http" { load_balancer_arn = aws_lb.api.arn port = 80 protocol = "HTTP" default_action { type = "forward" target_group_arn = aws_lb_target_group.api.arn } }
resource "aws_iam_role" "task_exec" { name = "${var.app}-task-exec"
  assume_role_policy = jsonencode({Version="2012-10-17",Statement=[{Effect="Allow",Principal={Service="ecs-tasks.amazonaws.com"},Action="sts:AssumeRole"}]}) }
resource "aws_iam_role_policy_attachment" "exec_logs" { role = aws_iam_role.task_exec.name policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy" }
resource "aws_cloudwatch_log_group" "api" { name = "/ecs/${var.app}" retention_in_days = 14 }
resource "aws_ecs_task_definition" "api" {
  family = "${var.app}-task"; network_mode = "awsvpc"; requires_compatibilities = ["FARGATE"]; cpu = "256"; memory = "512";
  execution_role_arn = aws_iam_role.task_exec.arn
  container_definitions = jsonencode([{name="api",image=var.image,essential=true,portMappings=[{containerPort=3000,hostPort=3000}],
    environment=[{name="NODE_ENV",value=var.env}], logConfiguration={logDriver="awslogs",options={awslogs-group=aws_cloudwatch_log_group.api.name,awslogs-region=var.region,awslogs-stream-prefix="ecs"}}}])
}
resource "aws_ecs_service" "api" {
  name = "${var.app}-svc"; cluster = aws_ecs_cluster.this.arn; task_definition = aws_ecs_task_definition.api.arn; desired_count = 2; launch_type = "FARGATE"
  network_configuration { subnets=[aws_subnet.public_a.id]; assign_public_ip=true }
  load_balancer { target_group_arn=aws_lb_target_group.api.arn; container_name="api"; container_port=3000 }
}
