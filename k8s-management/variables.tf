variable "docker_username" {
  description = "Docker Hub Username"
  type        = string
  sensitive   = true
}

variable "docker_password" {
  description = "Docker Hub Password or Access Token"
  type        = string
  sensitive   = true
}

# Ensure your existing variables are still there
variable "namespace" {
  default = "jenkins"
}

variable "jenkins_version" {
  description = "The version of the Jenkins Helm chart"
  type        = string
  default     = "5.9.12" 
}