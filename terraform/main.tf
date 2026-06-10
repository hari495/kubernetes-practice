terraform {
  required_version = ">= 1.6"

  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "~> 0.4"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.14"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.31"
    }
  }
}

provider "kind" {}

resource "kind_cluster" "main" {
  name           = var.cluster_name
  wait_for_ready = true

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    node {
      role = "control-plane"

      # expose ports so ingress-nginx can serve HTTP/HTTPS from localhost
      extra_port_mappings {
        container_port = 80
        host_port      = 80
      }
      extra_port_mappings {
        container_port = 443
        host_port      = 443
      }
    }

    node {
      role = "worker"
    }

    node {
      role = "worker"
    }
  }
}

provider "helm" {
  kubernetes {
    host                   = kind_cluster.main.endpoint
    cluster_ca_certificate = base64decode(kind_cluster.main.cluster_ca_certificate)
    client_certificate     = base64decode(kind_cluster.main.client_certificate)
    client_key             = base64decode(kind_cluster.main.client_key)
  }
}

provider "kubernetes" {
  host                   = kind_cluster.main.endpoint
  cluster_ca_certificate = base64decode(kind_cluster.main.cluster_ca_certificate)
  client_certificate     = base64decode(kind_cluster.main.client_certificate)
  client_key             = base64decode(kind_cluster.main.client_key)
}

resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_version
  namespace        = "argocd"
  create_namespace = true

  set {
    name  = "server.service.type"
    value = "NodePort"
  }

  # disable TLS on the argocd-server so we can access the UI without a cert
  set {
    name  = "configs.params.server\\.insecure"
    value = "true"
  }

  depends_on = [kind_cluster.main]
}

# install ingress-nginx so our Ingress resources actually route traffic
resource "helm_release" "ingress_nginx" {
  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  version          = "4.10.1"
  namespace        = "ingress-nginx"
  create_namespace = true

  set {
    name  = "controller.hostPort.enabled"
    value = "true"
  }

  set {
    name  = "controller.service.type"
    value = "NodePort"
  }

  depends_on = [kind_cluster.main]
}
