# Submission

Fork URL: https://github.com/myhuyenbubevo/devops-lab-terraform-vpc-clippy

## Files to commit

- [x] `terraform/` with your `.tf` files (the provided `userdata.sh.tftpl` stays as it is)

## Questions

Answer in your own words. Where a question asks for output, paste it in a code block.

### Q1. Paste `terraform output` and the response of `curl <url>/healthz`. Which resources did Terraform create and in which order? How did it know the order?

**Your answer:**

buvo@LAPTOP-HJM98DG3:~/devops-lab-terraform-vpc-clippy/terraform$ terraform output
subnet_ids = [
  "subnet-074c205653be50043",
  "subnet-0529b33926d1f37a4",
]
url = "http://44.204.120.155/"

buvo@LAPTOP-HJM98DG3:~/devops-lab-terraform-vpc-clippy/terraform$ curl "$(terraform output -raw url)healthz"
{"status":"ok","version":"0.2.0","uptime_seconds":363.84}

### Q2. Run `terraform destroy` then `terraform apply` again and paste the end of both. Is the new public IP the same? What does that tell you about Elastic IPs and about what you hand to customers?

**Your answer:**
buvo@LAPTOP-HJM98DG3:~/devops-lab-terraform-vpc-clippy/terraform$ terraform destroy
data.external.me: Reading...
data.external.me: Read complete after 2s [id=-]
data.aws_ssm_parameter.ubuntu: Reading...
data.aws_availability_zones.available: Reading...
aws_vpc.main: Refreshing state... [id=vpc-0031d9cd9e2a372a7]
data.aws_ssm_parameter.ubuntu: Read complete after 1s [id=/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id]
data.aws_availability_zones.available: Read complete after 1s [id=us-east-1]
aws_subnet.public[0]: Refreshing state... [id=subnet-074c205653be50043]
aws_security_group.clippy: Refreshing state... [id=sg-0e5558519b90c94f2]
aws_subnet.public[1]: Refreshing state... [id=subnet-0529b33926d1f37a4]
aws_internet_gateway.igw: Refreshing state... [id=igw-01fd6c6ba2410e281]
aws_route_table.public: Refreshing state... [id=rtb-086ed47563429bea3]
aws_vpc_security_group_egress_rule.all_outbound: Refreshing state... [id=sgr-002beedb346c8487d]
aws_vpc_security_group_ingress_rule.ssh: Refreshing state... [id=sgr-0cd1519dfc4f27cd1]
aws_vpc_security_group_ingress_rule.http: Refreshing state... [id=sgr-05711dd98046cb789]
aws_route_table_association.public[0]: Refreshing state... [id=rtbassoc-09b952cc3614d73f8]
aws_route_table_association.public[1]: Refreshing state... [id=rtbassoc-037e01b62e90d6e62]
aws_instance.clippy: Refreshing state... [id=i-0cc94ac307060aa9f]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the
following symbols:
  - destroy

Terraform will perform the following actions:

  # aws_instance.clippy will be destroyed
  - resource "aws_instance" "clippy" {
      - ami                                  = (sensitive value) -> null
      - arn                                  = "arn:aws:ec2:us-east-1:686699774218:instance/i-0cc94ac307060aa9f" -> null
      - associate_public_ip_address          = true -> null
      - availability_zone                    = "us-east-1a" -> null
      - disable_api_stop                     = false -> null
      - disable_api_termination              = false -> null
      - ebs_optimized                        = false -> null
      - force_destroy                        = false -> null
      - get_password_data                    = false -> null
      - hibernation                          = false -> null
      - id                                   = "i-0cc94ac307060aa9f" -> null
      - instance_initiated_shutdown_behavior = "stop" -> null
      - instance_state                       = "running" -> null
      - instance_type                        = "t3.micro" -> null
      - ipv6_address_count                   = 0 -> null
      - ipv6_addresses                       = [] -> null
      - monitoring                           = false -> null
      - placement_partition_number           = 0 -> null
      - primary_network_interface_id         = "eni-0dc729313ef465288" -> null
      - private_dns                          = "ip-10-20-0-168.ec2.internal" -> null
      - private_ip                           = "10.20.0.168" -> null
      - public_dns                           = "ec2-44-204-120-155.compute-1.amazonaws.com" -> null
      - public_ip                            = "44.204.120.155" -> null
      - region                               = "us-east-1" -> null
      - secondary_private_ips                = [] -> null
      - security_groups                      = [] -> null
      - source_dest_check                    = true -> null
      - subnet_id                            = "subnet-074c205653be50043" -> null
      - tags                                 = {
          - "Name" = "clippy-staging"
        } -> null
      - tags_all                             = {
          - "Name"    = "clippy-staging"
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
      - tenancy                              = "default" -> null
      - user_data                            = <<-EOT
            #!/bin/bash
            # Runs once, as root, when the server first boots (cloud-init user data). Provided: it is not the point of the lab.
            set -euxo pipefail
            export DEBIAN_FRONTEND=noninteractive
            apt-get update -y
            apt-get install -y python3-venv git
            id clippy >/dev/null 2>&1 || useradd --system --home /opt/clippy --shell /usr/sbin/nologin clippy
            git clone --branch v0.2.0 --depth 1 https://github.com/professordiogodev/clippy /opt/clippy
            python3 -m venv /opt/clippy/.venv
            /opt/clippy/.venv/bin/pip install -q -r /opt/clippy/requirements.txt
            chown -R clippy:clippy /opt/clippy
            TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H 'X-aws-ec2-metadata-token-ttl-seconds: 60')
            PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4)
            cat > /etc/systemd/system/clippy.service <<UNIT
            [Unit]
            Description=Clippy URL shortener
            After=network-online.target

            [Service]
            User=clippy
            WorkingDirectory=/opt/clippy
            Environment=BASE_URL=http://$PUBLIC_IP
            ExecStart=/opt/clippy/.venv/bin/uvicorn api.main:app --host 0.0.0.0 --port 80
            AmbientCapabilities=CAP_NET_BIND_SERVICE
            NoNewPrivileges=true
            Restart=on-failure

            [Install]
            WantedBy=multi-user.target
            UNIT
            systemctl daemon-reload
            systemctl enable --now clippy
        EOT -> null
      - user_data_replace_on_change          = false -> null
      - vpc_security_group_ids               = [
          - "sg-0e5558519b90c94f2",
        ] -> null
        # (9 unchanged attributes hidden)

      - capacity_reservation_specification {
          - capacity_reservation_preference = "open" -> null
        }

      - cpu_options {
          - core_count            = 1 -> null
          - threads_per_core      = 2 -> null
            # (2 unchanged attributes hidden)
        }

      - credit_specification {
          - cpu_credits = "unlimited" -> null
        }

      - enclave_options {
          - enabled = false -> null
        }

      - maintenance_options {
          - auto_recovery = "default" -> null
        }

      - metadata_options {
          - http_endpoint               = "enabled" -> null
          - http_protocol_ipv6          = "disabled" -> null
          - http_put_response_hop_limit = 2 -> null
          - http_tokens                 = "required" -> null
          - instance_metadata_tags      = "disabled" -> null
        }

      - primary_network_interface {
          - delete_on_termination = true -> null
          - network_interface_id  = "eni-0dc729313ef465288" -> null
        }

      - private_dns_name_options {
          - enable_resource_name_dns_a_record    = false -> null
          - enable_resource_name_dns_aaaa_record = false -> null
          - hostname_type                        = "ip-name" -> null
        }

      - root_block_device {
          - delete_on_termination = true -> null
          - device_name           = "/dev/sda1" -> null
          - encrypted             = false -> null
          - iops                  = 3000 -> null
          - tags                  = {
              - "lab"     = "terraform-vpc-clippy"
              - "student" = "my"
            } -> null
          - tags_all              = {
              - "lab"     = "terraform-vpc-clippy"
              - "student" = "my"
            } -> null
          - throughput            = 125 -> null
          - volume_id             = "vol-05df1ea43eeface71" -> null
          - volume_size           = 8 -> null
          - volume_type           = "gp3" -> null
            # (1 unchanged attribute hidden)
        }
    }

  # aws_internet_gateway.igw will be destroyed
  - resource "aws_internet_gateway" "igw" {
      - arn      = "arn:aws:ec2:us-east-1:686699774218:internet-gateway/igw-01fd6c6ba2410e281" -> null
      - id       = "igw-01fd6c6ba2410e281" -> null
      - owner_id = "686699774218" -> null
      - region   = "us-east-1" -> null
      - tags     = {
          - "Name" = "clippy-staging"
        } -> null
      - tags_all = {
          - "Name"    = "clippy-staging"
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
      - vpc_id   = "vpc-0031d9cd9e2a372a7" -> null
    }

  # aws_route_table.public will be destroyed
  - resource "aws_route_table" "public" {
      - arn              = "arn:aws:ec2:us-east-1:686699774218:route-table/rtb-086ed47563429bea3" -> null
      - id               = "rtb-086ed47563429bea3" -> null
      - owner_id         = "686699774218" -> null
      - propagating_vgws = [] -> null
      - region           = "us-east-1" -> null
      - route            = [
          - {
              - cidr_block                 = "0.0.0.0/0"
              - gateway_id                 = "igw-01fd6c6ba2410e281"
                # (12 unchanged attributes hidden)
            },
        ] -> null
      - tags             = {
          - "Name" = "clippy-staging-public"
        } -> null
      - tags_all         = {
          - "Name"    = "clippy-staging-public"
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
      - vpc_id           = "vpc-0031d9cd9e2a372a7" -> null
    }

  # aws_route_table_association.public[0] will be destroyed
  - resource "aws_route_table_association" "public" {
      - id             = "rtbassoc-09b952cc3614d73f8" -> null
      - region         = "us-east-1" -> null
      - route_table_id = "rtb-086ed47563429bea3" -> null
      - subnet_id      = "subnet-074c205653be50043" -> null
        # (1 unchanged attribute hidden)
    }

  # aws_route_table_association.public[1] will be destroyed
  - resource "aws_route_table_association" "public" {
      - id             = "rtbassoc-037e01b62e90d6e62" -> null
      - region         = "us-east-1" -> null
      - route_table_id = "rtb-086ed47563429bea3" -> null
      - subnet_id      = "subnet-0529b33926d1f37a4" -> null
        # (1 unchanged attribute hidden)
    }

  # aws_security_group.clippy will be destroyed
  - resource "aws_security_group" "clippy" {
      - arn                    = "arn:aws:ec2:us-east-1:686699774218:security-group/sg-0e5558519b90c94f2" -> null
      - description            = "Security group for clippy server" -> null
      - egress                 = [
          - {
              - cidr_blocks      = [
                  - "0.0.0.0/0",
                ]
              - from_port        = 0
              - ipv6_cidr_blocks = []
              - prefix_list_ids  = []
              - protocol         = "-1"
              - security_groups  = []
              - self             = false
              - to_port          = 0
                # (1 unchanged attribute hidden)
            },
        ] -> null
      - id                     = "sg-0e5558519b90c94f2" -> null
      - ingress                = [
          - {
              - cidr_blocks      = [
                  - "0.0.0.0/0",
                ]
              - from_port        = 80
              - ipv6_cidr_blocks = []
              - prefix_list_ids  = []
              - protocol         = "tcp"
              - security_groups  = []
              - self             = false
              - to_port          = 80
                # (1 unchanged attribute hidden)
            },
          - {
              - cidr_blocks      = [
                  - "95.91.244.57/32",
                ]
              - from_port        = 22
              - ipv6_cidr_blocks = []
              - prefix_list_ids  = []
              - protocol         = "tcp"
              - security_groups  = []
              - self             = false
              - to_port          = 22
                # (1 unchanged attribute hidden)
            },
        ] -> null
      - name                   = "clippy-staging-sg" -> null
      - owner_id               = "686699774218" -> null
      - region                 = "us-east-1" -> null
      - revoke_rules_on_delete = false -> null
      - tags                   = {
          - "Name" = "clippy-staging"
        } -> null
      - tags_all               = {
          - "Name"    = "clippy-staging"
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
      - vpc_id                 = "vpc-0031d9cd9e2a372a7" -> null
        # (1 unchanged attribute hidden)
    }

  # aws_subnet.public[0] will be destroyed
  - resource "aws_subnet" "public" {
      - arn                                            = "arn:aws:ec2:us-east-1:686699774218:subnet/subnet-074c205653be50043" -> null
      - assign_ipv6_address_on_creation                = false -> null
      - availability_zone                              = "us-east-1a" -> null
      - availability_zone_id                           = "use1-az1" -> null
      - cidr_block                                     = "10.20.0.0/24" -> null
      - enable_dns64                                   = false -> null
      - enable_lni_at_device_index                     = 0 -> null
      - enable_resource_name_dns_a_record_on_launch    = false -> null
      - enable_resource_name_dns_aaaa_record_on_launch = false -> null
      - id                                             = "subnet-074c205653be50043" -> null
      - ipv6_native                                    = false -> null
      - map_customer_owned_ip_on_launch                = false -> null
      - map_public_ip_on_launch                        = true -> null
      - owner_id                                       = "686699774218" -> null
      - private_dns_hostname_type_on_launch            = "ip-name" -> null
      - region                                         = "us-east-1" -> null
      - tags                                           = {
          - "Name" = "clippy-staging-public-0"
        } -> null
      - tags_all                                       = {
          - "Name"    = "clippy-staging-public-0"
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
      - vpc_id                                         = "vpc-0031d9cd9e2a372a7" -> null
        # (5 unchanged attributes hidden)
    }

  # aws_subnet.public[1] will be destroyed
  - resource "aws_subnet" "public" {
      - arn                                            = "arn:aws:ec2:us-east-1:686699774218:subnet/subnet-0529b33926d1f37a4" -> null
      - assign_ipv6_address_on_creation                = false -> null
      - availability_zone                              = "us-east-1b" -> null
      - availability_zone_id                           = "use1-az2" -> null
      - cidr_block                                     = "10.20.1.0/24" -> null
      - enable_dns64                                   = false -> null
      - enable_lni_at_device_index                     = 0 -> null
      - enable_resource_name_dns_a_record_on_launch    = false -> null
      - enable_resource_name_dns_aaaa_record_on_launch = false -> null
      - id                                             = "subnet-0529b33926d1f37a4" -> null
      - ipv6_native                                    = false -> null
      - map_customer_owned_ip_on_launch                = false -> null
      - map_public_ip_on_launch                        = true -> null
      - owner_id                                       = "686699774218" -> null
      - private_dns_hostname_type_on_launch            = "ip-name" -> null
      - region                                         = "us-east-1" -> null
      - tags                                           = {
          - "Name" = "clippy-staging-public-1"
        } -> null
      - tags_all                                       = {
          - "Name"    = "clippy-staging-public-1"
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
      - vpc_id                                         = "vpc-0031d9cd9e2a372a7" -> null
        # (5 unchanged attributes hidden)
    }

  # aws_vpc.main will be destroyed
  - resource "aws_vpc" "main" {
      - arn                                  = "arn:aws:ec2:us-east-1:686699774218:vpc/vpc-0031d9cd9e2a372a7" -> null
      - assign_generated_ipv6_cidr_block     = false -> null
      - cidr_block                           = "10.20.0.0/16" -> null
      - default_network_acl_id               = "acl-03b97d89594e2cff5" -> null
      - default_route_table_id               = "rtb-0e1bce426501d6c0f" -> null
      - default_security_group_id            = "sg-00da767fd3cb738ec" -> null
      - dhcp_options_id                      = "dopt-0d5b6b21a0df85bf4" -> null
      - enable_dns_hostnames                 = true -> null
      - enable_dns_support                   = true -> null
      - enable_network_address_usage_metrics = false -> null
      - id                                   = "vpc-0031d9cd9e2a372a7" -> null
      - instance_tenancy                     = "default" -> null
      - ipv6_netmask_length                  = 0 -> null
      - main_route_table_id                  = "rtb-0e1bce426501d6c0f" -> null
      - network_firewall_association         = [] -> null
      - owner_id                             = "686699774218" -> null
      - region                               = "us-east-1" -> null
      - tags                                 = {
          - "Name" = "clippy-staging"
        } -> null
      - tags_all                             = {
          - "Name"    = "clippy-staging"
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
        # (4 unchanged attributes hidden)
    }

  # aws_vpc_security_group_egress_rule.all_outbound will be destroyed
  - resource "aws_vpc_security_group_egress_rule" "all_outbound" {
      - arn                    = "arn:aws:ec2:us-east-1:686699774218:security-group-rule/sgr-002beedb346c8487d" -> null
      - cidr_ipv4              = "0.0.0.0/0" -> null
      - id                     = "sgr-002beedb346c8487d" -> null
      - ip_protocol            = "-1" -> null
      - region                 = "us-east-1" -> null
      - security_group_id      = "sg-0e5558519b90c94f2" -> null
      - security_group_rule_id = "sgr-002beedb346c8487d" -> null
      - tags_all               = {
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
    }

  # aws_vpc_security_group_ingress_rule.http will be destroyed
  - resource "aws_vpc_security_group_ingress_rule" "http" {
      - arn                    = "arn:aws:ec2:us-east-1:686699774218:security-group-rule/sgr-05711dd98046cb789" -> null
      - cidr_ipv4              = "0.0.0.0/0" -> null
      - from_port              = 80 -> null
      - id                     = "sgr-05711dd98046cb789" -> null
      - ip_protocol            = "tcp" -> null
      - region                 = "us-east-1" -> null
      - security_group_id      = "sg-0e5558519b90c94f2" -> null
      - security_group_rule_id = "sgr-05711dd98046cb789" -> null
      - tags_all               = {
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
      - to_port                = 80 -> null
    }

  # aws_vpc_security_group_ingress_rule.ssh will be destroyed
  - resource "aws_vpc_security_group_ingress_rule" "ssh" {
      - arn                    = "arn:aws:ec2:us-east-1:686699774218:security-group-rule/sgr-0cd1519dfc4f27cd1" -> null
      - cidr_ipv4              = "95.91.244.57/32" -> null
      - from_port              = 22 -> null
      - id                     = "sgr-0cd1519dfc4f27cd1" -> null
      - ip_protocol            = "tcp" -> null
      - region                 = "us-east-1" -> null
      - security_group_id      = "sg-0e5558519b90c94f2" -> null
      - security_group_rule_id = "sgr-0cd1519dfc4f27cd1" -> null
      - tags_all               = {
          - "lab"     = "terraform-vpc-clippy"
          - "student" = "my"
        } -> null
      - to_port                = 22 -> null
    }

Plan: 0 to add, 0 to change, 12 to destroy.

Changes to Outputs:
  - subnet_ids = [
      - "subnet-074c205653be50043",
      - "subnet-0529b33926d1f37a4",
    ] -> null
  - url        = "http://44.204.120.155/" -> null

Do you really want to destroy all resources?
  Terraform will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: yes

aws_vpc_security_group_egress_rule.all_outbound: Destroying... [id=sgr-002beedb346c8487d]
aws_vpc_security_group_ingress_rule.ssh: Destroying... [id=sgr-0cd1519dfc4f27cd1]
aws_vpc_security_group_ingress_rule.http: Destroying... [id=sgr-05711dd98046cb789]
aws_instance.clippy: Destroying... [id=i-0cc94ac307060aa9f]
aws_vpc_security_group_egress_rule.all_outbound: Destruction complete after 0s
aws_vpc_security_group_ingress_rule.http: Destruction complete after 0s
aws_vpc_security_group_ingress_rule.ssh: Destruction complete after 1s
aws_instance.clippy: Still destroying... [id=i-0cc94ac307060aa9f, 00m10s elapsed]
aws_instance.clippy: Still destroying... [id=i-0cc94ac307060aa9f, 00m20s elapsed]
aws_instance.clippy: Destruction complete after 20s
aws_route_table_association.public[1]: Destroying... [id=rtbassoc-037e01b62e90d6e62]
aws_security_group.clippy: Destroying... [id=sg-0e5558519b90c94f2]
aws_route_table_association.public[0]: Destroying... [id=rtbassoc-09b952cc3614d73f8]
aws_route_table_association.public[1]: Destruction complete after 1s
aws_route_table_association.public[0]: Destruction complete after 1s
aws_route_table.public: Destroying... [id=rtb-086ed47563429bea3]
aws_subnet.public[0]: Destroying... [id=subnet-074c205653be50043]
aws_subnet.public[1]: Destroying... [id=subnet-0529b33926d1f37a4]
aws_security_group.clippy: Destruction complete after 1s
aws_subnet.public[1]: Destruction complete after 1s
aws_subnet.public[0]: Destruction complete after 1s
aws_route_table.public: Destruction complete after 1s
aws_internet_gateway.igw: Destroying... [id=igw-01fd6c6ba2410e281]
aws_internet_gateway.igw: Destruction complete after 1s
aws_vpc.main: Destroying... [id=vpc-0031d9cd9e2a372a7]
aws_vpc.main: Destruction complete after 0s

Destroy complete! Resources: 12 destroyed.

buvo@LAPTOP-HJM98DG3:~/devops-lab-terraform-vpc-clippy/terraform$ terraform apply
data.external.me: Reading...
data.external.me: Read complete after 2s [id=-]
data.aws_availability_zones.available: Reading...
data.aws_ssm_parameter.ubuntu: Reading...
data.aws_ssm_parameter.ubuntu: Read complete after 0s [id=/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id]
data.aws_availability_zones.available: Read complete after 0s [id=us-east-1]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the
following symbols:
  + create

Terraform will perform the following actions:

  # aws_instance.clippy will be created
  + resource "aws_instance" "clippy" {
      + ami                                  = (sensitive value)
      + arn                                  = (known after apply)
      + associate_public_ip_address          = true
      + availability_zone                    = (known after apply)
      + disable_api_stop                     = (known after apply)
      + disable_api_termination              = (known after apply)
      + ebs_optimized                        = (known after apply)
      + enable_primary_ipv6                  = (known after apply)
      + force_destroy                        = false
      + get_password_data                    = false
      + host_id                              = (known after apply)
      + host_resource_group_arn              = (known after apply)
      + iam_instance_profile                 = (known after apply)
      + id                                   = (known after apply)
      + instance_initiated_shutdown_behavior = (known after apply)
      + instance_lifecycle                   = (known after apply)
      + instance_state                       = (known after apply)
      + instance_type                        = "t3.micro"
      + ipv6_address_count                   = (known after apply)
      + ipv6_addresses                       = (known after apply)
      + key_name                             = (known after apply)
      + monitoring                           = (known after apply)
      + outpost_arn                          = (known after apply)
      + password_data                        = (known after apply)
      + placement_group                      = (known after apply)
      + placement_group_id                   = (known after apply)
      + placement_partition_number           = (known after apply)
      + primary_network_interface_id         = (known after apply)
      + private_dns                          = (known after apply)
      + private_ip                           = (known after apply)
      + public_dns                           = (known after apply)
      + public_ip                            = (known after apply)
      + region                               = "us-east-1"
      + secondary_private_ips                = (known after apply)
      + security_groups                      = (known after apply)
      + source_dest_check                    = true
      + spot_instance_request_id             = (known after apply)
      + subnet_id                            = (known after apply)
      + tags                                 = {
          + "Name" = "clippy-staging"
        }
      + tags_all                             = {
          + "Name"    = "clippy-staging"
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
      + tenancy                              = (known after apply)
      + user_data                            = <<-EOT
            #!/bin/bash
            # Runs once, as root, when the server first boots (cloud-init user data). Provided: it is not the point of the lab.
            set -euxo pipefail
            export DEBIAN_FRONTEND=noninteractive
            apt-get update -y
            apt-get install -y python3-venv git
            id clippy >/dev/null 2>&1 || useradd --system --home /opt/clippy --shell /usr/sbin/nologin clippy
            git clone --branch v0.2.0 --depth 1 https://github.com/professordiogodev/clippy /opt/clippy
            python3 -m venv /opt/clippy/.venv
            /opt/clippy/.venv/bin/pip install -q -r /opt/clippy/requirements.txt
            chown -R clippy:clippy /opt/clippy
            TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H 'X-aws-ec2-metadata-token-ttl-seconds: 60')
            PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4)
            cat > /etc/systemd/system/clippy.service <<UNIT
            [Unit]
            Description=Clippy URL shortener
            After=network-online.target

            [Service]
            User=clippy
            WorkingDirectory=/opt/clippy
            Environment=BASE_URL=http://$PUBLIC_IP
            ExecStart=/opt/clippy/.venv/bin/uvicorn api.main:app --host 0.0.0.0 --port 80
            AmbientCapabilities=CAP_NET_BIND_SERVICE
            NoNewPrivileges=true
            Restart=on-failure

            [Install]
            WantedBy=multi-user.target
            UNIT
            systemctl daemon-reload
            systemctl enable --now clippy
        EOT
      + user_data_base64                     = (known after apply)
      + user_data_replace_on_change          = false
      + vpc_security_group_ids               = (known after apply)

      + capacity_reservation_specification (known after apply)

      + cpu_options (known after apply)

      + ebs_block_device (known after apply)

      + enclave_options (known after apply)

      + ephemeral_block_device (known after apply)

      + instance_market_options (known after apply)

      + maintenance_options (known after apply)

      + metadata_options {
          + http_endpoint               = "enabled"
          + http_protocol_ipv6          = "disabled"
          + http_put_response_hop_limit = (known after apply)
          + http_tokens                 = "required"
          + instance_metadata_tags      = (known after apply)
        }

      + network_interface (known after apply)

      + primary_network_interface (known after apply)

      + private_dns_name_options (known after apply)

      + root_block_device (known after apply)

      + secondary_network_interface (known after apply)
    }

  # aws_internet_gateway.igw will be created
  + resource "aws_internet_gateway" "igw" {
      + arn      = (known after apply)
      + id       = (known after apply)
      + owner_id = (known after apply)
      + region   = "us-east-1"
      + tags     = {
          + "Name" = "clippy-staging"
        }
      + tags_all = {
          + "Name"    = "clippy-staging"
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
      + vpc_id   = (known after apply)
    }

  # aws_route_table.public will be created
  + resource "aws_route_table" "public" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + region           = "us-east-1"
      + route            = [
          + {
              + cidr_block                 = "0.0.0.0/0"
              + gateway_id                 = (known after apply)
                # (12 unchanged attributes hidden)
            },
        ]
      + tags             = {
          + "Name" = "clippy-staging-public"
        }
      + tags_all         = {
          + "Name"    = "clippy-staging-public"
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
      + vpc_id           = (known after apply)
    }

  # aws_route_table_association.public[0] will be created
  + resource "aws_route_table_association" "public" {
      + id             = (known after apply)
      + region         = "us-east-1"
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # aws_route_table_association.public[1] will be created
  + resource "aws_route_table_association" "public" {
      + id             = (known after apply)
      + region         = "us-east-1"
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # aws_security_group.clippy will be created
  + resource "aws_security_group" "clippy" {
      + arn                    = (known after apply)
      + description            = "Security group for clippy server"
      + egress                 = (known after apply)
      + id                     = (known after apply)
      + ingress                = (known after apply)
      + name                   = "clippy-staging-sg"
      + name_prefix            = (known after apply)
      + owner_id               = (known after apply)
      + region                 = "us-east-1"
      + revoke_rules_on_delete = false
      + tags                   = {
          + "Name" = "clippy-staging"
        }
      + tags_all               = {
          + "Name"    = "clippy-staging"
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
      + vpc_id                 = (known after apply)
    }

  # aws_subnet.public[0] will be created
  + resource "aws_subnet" "public" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.20.0.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block                                = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = true
      + network_firewall_connectivity_type             = (known after apply)
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + region                                         = "us-east-1"
      + tags                                           = {
          + "Name" = "clippy-staging-public-0"
        }
      + tags_all                                       = {
          + "Name"    = "clippy-staging-public-0"
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
      + vpc_id                                         = (known after apply)
    }

  # aws_subnet.public[1] will be created
  + resource "aws_subnet" "public" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1b"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.20.1.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block                                = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = true
      + network_firewall_connectivity_type             = (known after apply)
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + region                                         = "us-east-1"
      + tags                                           = {
          + "Name" = "clippy-staging-public-1"
        }
      + tags_all                                       = {
          + "Name"    = "clippy-staging-public-1"
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
      + vpc_id                                         = (known after apply)
    }

  # aws_vpc.main will be created
  + resource "aws_vpc" "main" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.20.0.0/16"
      + default_network_acl_id               = (known after apply)
      + default_route_table_id               = (known after apply)
      + default_security_group_id            = (known after apply)
      + dhcp_options_id                      = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + enable_network_address_usage_metrics = (known after apply)
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + ipv6_association_id                  = (known after apply)
      + ipv6_cidr_block                      = (known after apply)
      + ipv6_cidr_block_network_border_group = (known after apply)
      + main_route_table_id                  = (known after apply)
      + network_firewall_association         = (known after apply)
      + owner_id                             = (known after apply)
      + region                               = "us-east-1"
      + tags                                 = {
          + "Name" = "clippy-staging"
        }
      + tags_all                             = {
          + "Name"    = "clippy-staging"
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
    }

  # aws_vpc_security_group_egress_rule.all_outbound will be created
  + resource "aws_vpc_security_group_egress_rule" "all_outbound" {
      + arn                    = (known after apply)
      + cidr_ipv4              = "0.0.0.0/0"
      + id                     = (known after apply)
      + ip_protocol            = "-1"
      + region                 = "us-east-1"
      + security_group_id      = (known after apply)
      + security_group_rule_id = (known after apply)
      + tags_all               = {
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
    }

  # aws_vpc_security_group_ingress_rule.http will be created
  + resource "aws_vpc_security_group_ingress_rule" "http" {
      + arn                    = (known after apply)
      + cidr_ipv4              = "0.0.0.0/0"
      + from_port              = 80
      + id                     = (known after apply)
      + ip_protocol            = "tcp"
      + region                 = "us-east-1"
      + security_group_id      = (known after apply)
      + security_group_rule_id = (known after apply)
      + tags_all               = {
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
      + to_port                = 80
    }

  # aws_vpc_security_group_ingress_rule.ssh will be created
  + resource "aws_vpc_security_group_ingress_rule" "ssh" {
      + arn                    = (known after apply)
      + cidr_ipv4              = "95.91.244.57/32"
      + from_port              = 22
      + id                     = (known after apply)
      + ip_protocol            = "tcp"
      + region                 = "us-east-1"
      + security_group_id      = (known after apply)
      + security_group_rule_id = (known after apply)
      + tags_all               = {
          + "lab"     = "terraform-vpc-clippy"
          + "student" = "my"
        }
      + to_port                = 22
    }

Plan: 12 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + subnet_ids = [
      + (known after apply),
      + (known after apply),
    ]
  + url        = (known after apply)

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

aws_vpc.main: Creating...
aws_vpc.main: Creation complete after 3s [id=vpc-050a0c14a4d3e581e]
aws_subnet.public[1]: Creating...
aws_subnet.public[0]: Creating...
aws_internet_gateway.igw: Creating...
aws_security_group.clippy: Creating...
aws_internet_gateway.igw: Creation complete after 1s [id=igw-073f9eb11023dce5d]
aws_route_table.public: Creating...
aws_route_table.public: Creation complete after 2s [id=rtb-0bd7856645caf5d07]
aws_security_group.clippy: Creation complete after 4s [id=sg-0b1d3a0b07827ffee]
aws_vpc_security_group_egress_rule.all_outbound: Creating...
aws_vpc_security_group_ingress_rule.http: Creating...
aws_vpc_security_group_ingress_rule.ssh: Creating...
aws_vpc_security_group_ingress_rule.ssh: Creation complete after 0s [id=sgr-0e6eab448dd27ec20]
aws_vpc_security_group_egress_rule.all_outbound: Creation complete after 0s [id=sgr-0399a3ea71d1bdda0]
aws_vpc_security_group_ingress_rule.http: Creation complete after 0s [id=sgr-06643420fe2e4b128]
aws_subnet.public[1]: Still creating... [00m10s elapsed]
aws_subnet.public[0]: Still creating... [00m10s elapsed]
aws_subnet.public[0]: Creation complete after 12s [id=subnet-06b2eb42c0f7808b8]
aws_subnet.public[1]: Creation complete after 12s [id=subnet-0f99d759c2a2030d9]
aws_route_table_association.public[0]: Creating...
aws_route_table_association.public[1]: Creating...
aws_route_table_association.public[0]: Creation complete after 1s [id=rtbassoc-009a3c01eebb662d1]
aws_route_table_association.public[1]: Creation complete after 1s [id=rtbassoc-0b89aca20752a6b39]
aws_instance.clippy: Creating...
aws_instance.clippy: Still creating... [00m10s elapsed]
aws_instance.clippy: Creation complete after 14s [id=i-09913ee0a4073eb9d]

Apply complete! Resources: 12 added, 0 changed, 0 destroyed.

Outputs:

subnet_ids = [
  "subnet-06b2eb42c0f7808b8",
  "subnet-0f99d759c2a2030d9",
]
url = "http://32.197.192.183/"


Q: IP adress changed 

### Q3. Paste the output of `./verify.sh`. It must end with **ALL CHECKS PASSED**.

**Your answer:**

buvo@LAPTOP-HJM98DG3:~/devops-lab-terraform-vpc-clippy$ ./verify.sh
Your handle (from your IAM user name): my
== Your code ==
PASS  terraform fmt -check is clean
PASS  variable my_ip_cidr exists, has NO default and has a validation block
PASS  the subnets use count or for_each (not copy-pasted blocks)
PASS  cidrsubnet() is used to carve the subnets out of the VPC range
PASS  user data comes from templatefile()
PASS  no state file, .terraform/ or tfvars committed
PASS  no AWS keys in the repository
== The infrastructure in AWS ==
PASS  a VPC tagged lab=terraform-vpc-clippy exists
PASS  two subnets in two different availability zones
PASS  every subnet lies inside the VPC range and is a /24
PASS  an internet gateway is attached
PASS  both subnets route 0.0.0.0/0 to the internet gateway
PASS  no NAT Gateway (it would cost money and this lab does not need one)
PASS  exactly one running server named clippy-staging, type t3.micro
PASS  IMDSv2 is required
PASS  the server is in the first subnet and has a public IP
PASS  security group: port 80 from anywhere, port 22 from ONE /32 address, nothing else
== The live app ==
PASS  GET http://<public ip>/healthz answers 200 (the user data finished; this takes 1-2 minutes after apply)
PASS  POST /shorten returns a short link
== Terraform state ==
PASS  the state tracks the VPC, the subnets and the server
PASS  terraform plan finds nothing to change
PASS  terraform output url prints the address

ALL CHECKS PASSED (22/22)

### Q4. **Tear down.** Paste the output of `./verify-teardown.sh`. It must end with **TEARDOWN VERIFIED**.

**Your answer:**

buvo@LAPTOP-HJM98DG3:~/devops-lab-terraform-vpc-clippy$ ./verify-teardown.sh
Checking account 686699774218, region us-east-1
Your handle: my
PASS  no running EC2 instance tagged lab=terraform-vpc-clippy and student=my
PASS  no VPC tagged lab=terraform-vpc-clippy and student=my
PASS  no internet gateway tagged lab=terraform-vpc-clippy and student=my
PASS  no security group tagged lab=terraform-vpc-clippy and student=my
PASS  no Elastic IP tagged lab=terraform-vpc-clippy and student=my

TEARDOWN VERIFIED (5/5) in account 686699774218
