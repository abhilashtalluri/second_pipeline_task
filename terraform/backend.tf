
terraform {
  backend "s3" {
    bucket       = "second-pipeline-task-tfstate"
    key          = "servers_state_file/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
