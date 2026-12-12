# Use existing default VPC and its Internet Gateway
data "aws_vpc" "default" {
  default = true
}

data "aws_internet_gateway" "default" {
  filter {
    name   = "attachment.vpc-id"
    values = [data.aws_vpc.default.id]
  }
} ## exisitng IG

data "aws_availability_zones" "available" {
  state = "available"
}

# Public Subnet for Web / App Server
resource "aws_subnet" "public" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = cidrsubnet(data.aws_vpc.default.cidr_block, 8, 200)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "public-web-subnet"
    Tier = "public"
  }
}

# Private Subnet for MongoDB Server (no internet access)
resource "aws_subnet" "private" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = cidrsubnet(data.aws_vpc.default.cidr_block, 8, 201)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "private-db-subnet"
    Tier = "private"
  }
}

# Route table for Public Subnet (routes 0.0.0.0/0 to the default VPC's Internet Gateway)
resource "aws_route_table" "public" {
  vpc_id = data.aws_vpc.default.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = data.aws_internet_gateway.default.id
  }

  tags = {
    Name = "public-route-table"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Route table for Private Subnet (local VPC routes only -> no internet access)
resource "aws_route_table" "private" {
  vpc_id = data.aws_vpc.default.id

  tags = {
    Name = "private-route-table"
  }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# Security Group for Public Web / App Server
resource "aws_security_group" "web_sg" {
  name        = "web-server-sg"
  description = "Allow HTTP, App (3000), and SSH access to web server"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "web-server-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web_sg.id
  description       = "Allow HTTP traffic"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "web_app" {
  security_group_id = aws_security_group.web_sg.id
  description       = "Allow Node.js app traffic on port 3000"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 3000
  ip_protocol       = "tcp"
  to_port           = 3000
}

resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
  security_group_id = aws_security_group.web_sg.id
  description       = "Allow SSH access"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "web_all_out" {
  security_group_id = aws_security_group.web_sg.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# Security Group for Private MongoDB Server (accessible only from Web Server SG)
resource "aws_security_group" "db_sg" {
  name        = "db-server-sg"
  description = "Allow MongoDB and SSH access only from web server security group"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "db-server-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "db_mongodb_from_web" {
  security_group_id            = aws_security_group.db_sg.id
  description                  = "Allow MongoDB (27017) from web server"
  referenced_security_group_id = aws_security_group.web_sg.id
  from_port                    = 27017
  ip_protocol                  = "tcp"
  to_port                      = 27017
}

resource "aws_vpc_security_group_ingress_rule" "db_ssh_from_web" {
  security_group_id            = aws_security_group.db_sg.id
  description                  = "Allow SSH from web server (bastion) for management/Ansible"
  referenced_security_group_id = aws_security_group.web_sg.id
  from_port                    = 22
  ip_protocol                  = "tcp"
  to_port                      = 22
}

resource "aws_vpc_security_group_egress_rule" "db_vpc_out" {
  security_group_id = aws_security_group.db_sg.id
  description       = "Allow outbound traffic within default VPC"
  cidr_ipv4         = data.aws_vpc.default.cidr_block
  ip_protocol       = "-1"
}
