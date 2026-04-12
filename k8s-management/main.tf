terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

provider "helm" {
  kubernetes = {
    config_path = "~/.kube/config"
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

# 1. Automatically create the Docker Hub credentials secret
resource "kubernetes_secret" "docker_hub_creds" {
  metadata {
    name      = "docker-hub-creds"
    namespace = var.namespace
  }

  type = "kubernetes.io/dockerconfigjson"

  # Add this block:
  depends_on = [helm_release.jenkins]

  data = {
    ".dockerconfigjson" = jsonencode({
      auths = {
        "https://index.docker.io/v1/" = {
          auth = base64encode("${var.docker_username}:${var.docker_password}")
        }
      }
    })
  }
}

# 2. Deploy Jenkins using your values.yaml
resource "helm_release" "jenkins" {
  name       = "jenkins"
  repository = "https://charts.jenkins.io"
  chart      = "jenkins"
  
  namespace        = var.namespace
  create_namespace = true
  version          = var.jenkins_version

  values = [
    file("values.yaml")
  ]
}

# 3. Grant Permissions
resource "kubernetes_cluster_role_binding" "jenkins_admin" {
  metadata {
    name = "jenkins-admin-binding"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "cluster-admin" 
  }

  subject {
    kind      = "ServiceAccount"
    name      = "default"
    namespace = var.namespace
  }

  depends_on = [helm_release.jenkins]
}