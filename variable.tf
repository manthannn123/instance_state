variable "region" {
  default     = "ap-south-1"
  description = "this is the region which i am builing all the resources at"
  type        = string
}

variable "email_id" {
  default     = "manthansawant456@gmail.com"
  description = "this is the email i want the alert to forward to"
  type        = string
}

variable "ami_id" {
  description = "this is the ami of amazonlinux 2023"
  default     = "ami-0ff5003538b60d5ec"
  type        = string
}

variable "keyword" {
  description = "this is the keypair used to access the instance from the ssh"
  default     = "linux-all-key-pair"
  type        = string
}

variable "instance" {
  description = "this is the instance used to launch ec2"
  default     = "t3.micro"
  type        = string
}
