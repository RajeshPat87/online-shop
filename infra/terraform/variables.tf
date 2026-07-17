# BLOCK 5: variable blocks
variable "cluster_name" {
  description = "Name of the kind cluster"
  type        = string
  default     = "online-shop"
}

variable "worker_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 2

  validation {
    condition     = var.worker_count >= 1 && var.worker_count <= 5
    error_message = "worker_count must be between 1 and 5."
  }
}

variable "http_host_port" {
  description = "Host port mapped to ingress HTTP (container port 80)"
  type        = number
  default     = 8080
}

variable "https_host_port" {
  description = "Host port mapped to ingress HTTPS (container port 443)"
  type        = number
  default     = 8443
}
