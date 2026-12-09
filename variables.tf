variable "instance_type" {
  description = "The instance type for the EC2 instance "
  type        = string
  default     = "t2.micro"
}
variable "Environment" {
  description = "The environment for the EC2 instance"
  type        = string
  default     = "Dev"
}
variable "Name" {
  description = "The name for the EC2 instance"
  type        = string
  default     = "Dev-Instance"
}

variable "instance_count" {
  description = "The number of EC2 instances to create"
  type        = number
  default     = 2
}