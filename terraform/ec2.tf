// for application server 

resource "aws_instance" "web_server" {
  ami                         = var.webapp.ami_id
  instance_type               = var.webapp.instance_type
  key_name                    = var.webapp.key_name
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true

  tags = {
    Name = "web-server"
  }
}


// for DB server 
resource "aws_instance" "db_server" {
  ami                         = var.db.ami_id
  instance_type               = var.db.instance_type
  key_name                    = var.db.key_name
  subnet_id                   = aws_subnet.private.id
  vpc_security_group_ids      = [aws_security_group.db_sg.id]
  associate_public_ip_address = false

  tags = {
    Name = "db-server"
  }
}
