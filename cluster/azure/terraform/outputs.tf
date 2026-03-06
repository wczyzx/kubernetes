output "resource_group_name" {
  description = "Name of the Azure Resource Group containing all cluster resources."
  value       = azurerm_resource_group.kube.name
}

output "cluster_name" {
  description = "Name of the AKS cluster."
  value       = azurerm_kubernetes_cluster.kube.name
}

output "cluster_fqdn" {
  description = "Fully-qualified domain name of the AKS API server."
  value       = azurerm_kubernetes_cluster.kube.fqdn
}

output "kube_config_raw" {
  description = "Raw kubeconfig file contents. Write to ~/.kube/config or use KUBECONFIG env var."
  value       = azurerm_kubernetes_cluster.kube.kube_config_raw
  sensitive   = true
}

output "host" {
  description = "Kubernetes API server endpoint."
  value       = azurerm_kubernetes_cluster.kube.kube_config[0].host
  sensitive   = true
}

output "client_certificate" {
  description = "Base64-encoded client certificate for authenticating to the API server."
  value       = azurerm_kubernetes_cluster.kube.kube_config[0].client_certificate
  sensitive   = true
}

output "client_key" {
  description = "Base64-encoded client key for authenticating to the API server."
  value       = azurerm_kubernetes_cluster.kube.kube_config[0].client_key
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Base64-encoded cluster CA certificate."
  value       = azurerm_kubernetes_cluster.kube.kube_config[0].cluster_ca_certificate
  sensitive   = true
}

output "node_resource_group" {
  description = "Auto-generated resource group that AKS uses for node infrastructure."
  value       = azurerm_kubernetes_cluster.kube.node_resource_group
}

output "container_registry_login_server" {
  description = "Login server URL for the Azure Container Registry (if enabled)."
  value       = var.enable_container_registry ? azurerm_container_registry.kube[0].login_server : null
}
