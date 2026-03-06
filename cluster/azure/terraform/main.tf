locals {
  name_prefix = var.deploy_id
  tags        = merge(var.tags, { deploy-id = local.name_prefix })
}

# ---------------------------------------------------------------------------
# Resource Group
# ---------------------------------------------------------------------------
resource "azurerm_resource_group" "kube" {
  name     = local.name_prefix
  location = var.location
  tags     = local.tags
}

# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------
resource "azurerm_virtual_network" "kube" {
  name                = "${local.name_prefix}-vnet"
  resource_group_name = azurerm_resource_group.kube.name
  location            = azurerm_resource_group.kube.location
  address_space       = [var.vnet_address_space]
  tags                = local.tags
}

resource "azurerm_subnet" "nodes" {
  name                 = "${local.name_prefix}-nodes-subnet"
  resource_group_name  = azurerm_resource_group.kube.name
  virtual_network_name = azurerm_virtual_network.kube.name
  address_prefixes     = [var.subnet_address_prefix]
}

# ---------------------------------------------------------------------------
# AKS Cluster
# ---------------------------------------------------------------------------
resource "azurerm_kubernetes_cluster" "kube" {
  name                = local.name_prefix
  resource_group_name = azurerm_resource_group.kube.name
  location            = azurerm_resource_group.kube.location
  dns_prefix          = local.name_prefix
  kubernetes_version  = var.kubernetes_version != "" ? var.kubernetes_version : null
  tags                = local.tags

  # System node pool — hosts kube-system workloads
  default_node_pool {
    name           = "system"
    node_count     = 1
    vm_size        = var.master_vm_size
    vnet_subnet_id = azurerm_subnet.nodes.id
    os_disk_size_gb = 30

    node_labels = {
      "kubernetes.io/role" = "master"
    }
  }

  linux_profile {
    admin_username = var.admin_username

    ssh_key {
      key_data = var.ssh_public_key
    }
  }

  network_profile {
    network_plugin    = "azure"
    service_cidr      = var.service_cidr
    dns_service_ip    = var.dns_service_ip
    load_balancer_sku = "standard"
  }

  identity {
    type = "SystemAssigned"
  }
}

# Worker node pool — general-purpose Kubernetes worker nodes
resource "azurerm_kubernetes_cluster_node_pool" "workers" {
  name                  = "workers"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.kube.id
  vm_size               = var.node_vm_size
  node_count            = var.node_count
  vnet_subnet_id        = azurerm_subnet.nodes.id
  os_disk_size_gb       = 30
  tags                  = local.tags

  node_labels = {
    "kubernetes.io/role" = "node"
  }
}

# ---------------------------------------------------------------------------
# Azure Container Registry (optional)
# ---------------------------------------------------------------------------
resource "azurerm_container_registry" "kube" {
  count = var.enable_container_registry ? 1 : 0

  name                = replace("${local.name_prefix}acr", "-", "")
  resource_group_name = azurerm_resource_group.kube.name
  location            = azurerm_resource_group.kube.location
  sku                 = var.acr_sku
  admin_enabled       = false
  tags                = local.tags
}

# Grant AKS the AcrPull role on the registry so nodes can pull images without
# explicit credentials.
resource "azurerm_role_assignment" "aks_acr_pull" {
  count = var.enable_container_registry ? 1 : 0

  principal_id                     = azurerm_kubernetes_cluster.kube.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                            = azurerm_container_registry.kube[0].id
  skip_service_principal_aad_check = true
}
