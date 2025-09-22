variable "region" { type = string  default = "us-east-1" }
variable "app"    { type = string  default = "demo-api" }
variable "env"    { type = string  default = "staging" }
variable "image"  { type = string  description = "Container image (ECR or Docker Hub)" }
