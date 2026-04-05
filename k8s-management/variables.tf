variable "namespace" {
  description = "The K8s namespace to deploy Jenkins into"
  type        = string
  default     = "jenkins"
}

variable "jenkins_version" {
  description = "The version of the Jenkins Helm chart"
  type        = string
  default     = null
}