## Part 0
Public IP
buvo@LAPTOP-HJM98DG3:~/devops-lab-terraform-vpc-clippy$ curl -s https://checkip.amazonaws.com
95.91.244.57
Q1:  userdata.sh.tftpl is installing python3 mit apt-get
Q2:
1. cloning repo of clippy to /opt/clippy
2. .venv installing virtual environment and installing dependencies of python
3. Service: creates clippy in systemd - cat shows data  - execstart = starting Uvicorn on Port 80, start with enable
Q3: 
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H 'X-aws-ec2-metadata-token-ttl-seconds: 60')
PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4)

To have better security (specifically against SSRF attacks).(SSRF = Server-Side Request Forgery - Stealing IP etc. and using it from someone else)

FQ: Internet Gateway + Route Table, booting -> server will start but script userdata.sh.tftpl will fail

## Part 1

resource "aws_subnet" "public" {
  count                   = 2   // build two subnets
  vpc_id                  = aws_vpc.main.id // connect to main vpc
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index) // creating IPs for subnets
  availability_zone       = data.aws_availability_zones.available.names[count.index] // distribute to 2 different data centers (0 /1)
  map_public_ip_on_launch = true // make it public subnets
  tags                    = { Name = "clippy-staging-public-${count.index}" }
}

resource "aws_route_table" "public" { // create route table
  vpc_id = aws_vpc.main.id // creates public route table in VPC
  route {
    cidr_block = "0.0.0.0/0" // any IP-adresse from the internet
    gateway_id = aws_internet_gateway.igw.id // all blocks have to pass through the gateway igw
  }
  tags = { Name = "clippy-staging-public" }
}

resource "aws_route_table_association" "public" { // directing route table like connecting to the subnets
  count          = 2 // means for both subnets
  subnet_id      = aws_subnet.public[count.index].id // choosing the subnet
  route_table_id = aws_route_table.public.id // sign tfor the subnets
}

