# Public Application Server
webapp = {
  ami_id          = "ami-0bea84de378110048"
  instance_type   = "t3.micro"
  key_name        = "EC2login"
  allow_public_ip = true
}

# Private Database Server (MongoDB)
db = {
  ami_id        = "ami-0bea84de378110048"
  instance_type = "t3.micro"
  key_name      = "EC2login"
}
