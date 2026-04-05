terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
    # Added the Kubernetes provider to handle RBAC
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

# The Helm provider handles the Jenkins installation
provider "helm" {
  kubernetes = {
    config_path = "~/.kube/config"
  }
}

# The Kubernetes provider handles the permissions/RBAC
provider "kubernetes" {
  config_path = "~/.kube/config"
}

# 1. Deploy Jenkins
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

# 2. Grant Jenkins Agent "God Mode" Permissions
# This replaces the manual 'kubectl create clusterrolebinding' command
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
    name      = "default"        # The default account used by the Agent pods
    namespace = var.namespace    # This pulls from your variables.tf
  }

  # Ensure the namespace exists before trying to bind to a service account inside it
  depends_on = [helm_release.jenkins]
}