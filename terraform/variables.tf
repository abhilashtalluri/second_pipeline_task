variable "webapp" {
  type = object({
    ami_id          = string
    instance_type   = string
    key_name        = string
    allow_public_ip = bool
  })
  description = "These are details for the web server"
}

variable "db" {
  type = object({
    ami_id        = string
    instance_type = string
    key_name      = string
  })
  description = "These are details for the db server"
}
