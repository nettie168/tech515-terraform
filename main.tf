# Create EC2 Instance

# Uses aws access key ID and aws secret key
# which are set up as user environment variables

# cloud provider - AWS
provider "aws" {
# region - Ireland (eu-west-1)
  region = "eu-west-1"
}

# Use an existing AWS ssh key pair by name
data "aws_key_pair" "existing" {
  key_name = "tech515-nettie-aws"
}

#data "http" "my_ip" {
 # url = "https://ifconfig.me/ip"
#}

# security group for 22, 3000, and 80
resource "aws_security_group" "allow-22-3000-80" {
 name        = "tech515-nettie-tf-allow-port-22-3000-80"
 description = "Allow SSH, HTTP and 3000 to web server"

# allow incoming ssh from my local IP (found using curl https://ifconfig.me/ip)
ingress {
   description = "SSH ingress"
   from_port   = 22
   to_port     = 22
   protocol    = "tcp"
   cidr_blocks = ["51.7.150.150/32"]
   #cidr_blocks = ["${chomp(data.http.my_ip.response_body)}/32"]
 }

# allow incoming to 3000 from anywhere
ingress {
  description = "App port 3000"
  from_port   = 3000
  to_port     = 3000
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}

# allow incoming HTTP from anywhere
ingress {
  description = "HTTP"
  from_port   = 80
  to_port     = 80
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}

# allow outgoing to anywhere
egress {
   from_port   = 0
   to_port     = 0
   protocol    = "-1"
   cidr_blocks = ["0.0.0.0/0"]
}
}
 
# AWS EC2 Instance
resource "aws_instance" "app_instance" {
 
    # AMI ID ami-0c1c30571d2dae5c9 (for ubuntu 22.04 lts)
    ami = "ami-0c1c30571d2dae5c9"
 
    # type of instance to launch
    instance_type = "t3.micro"
 
    # adds a public ip to this instance
    associate_public_ip_address = true

    # Reference the existing ssh key pair
    key_name               = data.aws_key_pair.existing.key_name
    vpc_security_group_ids = [aws_security_group.allow-22-3000-80.id]
 
    # name of the aws instance
    tags = {
        Name = "tech515-nettie-tf-third-instance"
    }
}
 

# which AMI ID to use ami-0c1c30571d2dae5c9 (for ubuntu 22.04 lts)
# instance type - t3.micro
# need a public IP address

# name the instance tech515-nettie-tf-first-instance