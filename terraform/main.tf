terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    external = {
      source  = "hashicorp/external"
      version = "~> 2.3"
    }
  }
}

# Provided: your handle (your IAM user name, shortened). Everyone in this class shares one AWS account,
# so every resource is tagged with it and the checks only look at yours.
data "external" "me" {
  program = ["bash", "${path.module}/../.lab/handle.sh", "--json"]
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      lab     = "terraform-vpc-clippy"
      student = data.external.me.result.student
    }
  }
}

# Provided: the newest Ubuntu 24.04 image, read from the public AWS parameter store.
data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

# TODO 1: a data source for the availability zones of the region (state = "available").

# Example (done for you): the VPC and its internet gateway. Read how a resource block looks:
#   resource "TYPE" "NAME" { settings }   and another resource refers to it as TYPE.NAME.id
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  tags                 = { Name = "clippy-staging" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id # "the id of the VPC above"
  tags   = { Name = "clippy-staging" }
}

data "aws_availability_zones" "available" {
  state = "available"
}


# TODO 2: the rest of the network (use aws_vpc.main.id and aws_internet_gateway.igw.id, like the example)
#   - TWO public subnets, in two DIFFERENT availability zones, without copying the block twice
#     (count or for_each). Give each a /24 carved out of the VPC range with cidrsubnet().
#   - one route table with 0.0.0.0/0 -> the internet gateway, associated with both subnets

resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true
  tags                    = { Name = "clippy-staging-public-${count.index}" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "clippy-staging-public" }
}

resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}


# TODO 3: aws_security_group for the server
#   - HTTP (80) from anywhere
#   - SSH (22) from var.my_ip_cidr ONLY
#   - all outbound traffic
#   Use the separate aws_vpc_security_group_ingress_rule / egress_rule resources.

# 1. Die Security Group 
resource "aws_security_group" "clippy" {
  name        = "clippy-staging-sg"
  description = "Security group for clippy server"
  vpc_id      = aws_vpc.main.id # VPC id will be created when using terraform
  tags        = { Name = "clippy-staging" }
}

# 2. Rules (Ingress): HTTP (Port 80) von überall
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.clippy.id # Verweis auf die ID der Security Group oben
  cidr_ipv4         = "0.0.0.0/0"                  # IP-for "everywhere Internet"
  from_port         = 80                           # Start-Port für HTTP
  ip_protocol       = "tcp"                        # Protokoll (tcp oder udp)
  to_port           = 80                           # End-Port für HTTP
}

# 3. Eingehende Regel (Ingress): SSH (Port 22) NUR von deiner eigenen IP
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.clippy.id # Verweis auf die ID der Security Group oben
  cidr_ipv4         = var.my_ip_cidr               # Variable für deine eigene IP-Adresse (steht im TODO-Kommentar)
  from_port         = 22                           # Start-Port für SSH
  ip_protocol       = "tcp"                        # Protokoll (tcp oder udp)
  to_port           = 22                           # End-Port für SSH
}

# 4. Ausgehende Regel (Egress): Gesamter ausgehender Traffic erlaubt
resource "aws_vpc_security_group_egress_rule" "all_outbound" {
  security_group_id = aws_security_group.clippy.id # Verweis auf die ID der Security Group oben
  cidr_ipv4         = "0.0.0.0/0"                  # Ziel-Bereich für "überall ins Internet"
  ip_protocol       = "-1"                         # AWS-Code für "alle Protokolle & Ports" (Hinweis: -1)
}

#
# TODO 4: aws_instance "clippy"
#   - t3.micro, the image above, in the FIRST public subnet, with a public IP
#   - IMDSv2 required (metadata_options)
#   - user_data = templatefile("${path.module}/userdata.sh.tftpl", { clippy_ref = "v0.2.0" })
#   - tag Name = "clippy-staging"
#   - make sure the internet gateway route exists before the server boots (depends_on)
#
# Tag everything: the provider default_tags above already put lab = "terraform-vpc-clippy" on it.

resource "aws_instance" "clippy" {
  ami                         = data.aws_ssm_parameter.ubuntu.value
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public[0].id
  vpc_security_group_ids      = [aws_security_group.clippy.id]
  associate_public_ip_address = true

  metadata_options {
    http_tokens = "required"
  }

  user_data = templatefile("${path.module}/userdata.sh.tftpl", { clippy_ref = "v0.2.0" })

  depends_on = [aws_route_table_association.public]

  tags = { Name = "clippy-staging" }
}

