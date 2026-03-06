# Azure authentication
variable "subscription_id" {
  description = "Azure subscription ID (GUID)."
  type        = string
}

variable "tenant_id" {
  description = "Azure Active Directory tenant ID."
  type        = string
}

variable "client_id" {
  description = "Service principal client ID for authentication."
  type        = string
  default     = ""
}

variable "client_secret" {
  description = "Service principal client secret for authentication."
  type        = string
  sensitive   = true
  default     = ""
}

# Deployment identity
variable "deploy_id" {
  description = "Unique identifier for this deployment. Defaults to a timestamped name."
  type        = string
  default     = "kube"
}

variable "location" {
  description = "Azure region for all resources. Must use the compact form (e.g. 'westus')."
  type        = string
  default     = "westus"
}

# Cluster sizing
variable "node_count" {
  description = "Initial number of worker nodes."
  type        = number
  default     = 3
}

variable "master_vm_size" {
  description = "VM size for the AKS system node pool (control-plane nodes)."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "node_vm_size" {
  description = "VM size for the AKS user node pool (worker nodes)."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "kubernetes_version" {
  description = "Kubernetes version to deploy. Leave empty to use the latest supported version."
  type        = string
  default     = ""
}

# Networking
variable "vnet_address_space" {
  description = "CIDR block for the cluster Virtual Network."
  type        = string
  default     = "10.0.0.0/8"
}

variable "subnet_address_prefix" {
  description = "CIDR block for the AKS node subnet."
  type        = string
  default     = "10.240.0.0/16"
}

variable "service_cidr" {
  description = "CIDR block used for Kubernetes service IPs (must not overlap with VNet)."
  type        = string
  default     = "10.0.0.0/16"
}

variable "dns_service_ip" {
  description = "IP address within service_cidr assigned to the kube-dns service."
  type        = string
  default     = "10.0.0.10"
}

# Access
variable "admin_username" {
  description = "Admin username for Linux node VMs."
  type        = string
  default     = "kube"
}

variable "ssh_public_key" {
  description = "SSH public key to install on node VMs for admin access."
  type        = string
}

# Optional features
variable "enable_container_registry" {
  description = "Whether to create an Azure Container Registry and attach it to AKS."
  type        = bool
  default     = false
}

variable "acr_sku" {
  description = "SKU for the Azure Container Registry (Basic, Standard, or Premium)."
  type        = string
  default     = "Basic"
}

variable "tags" {
  description = "Map of tags to apply to all resources."
  type        = map(string)
  default = {
    managed-by = "terraform"
    project    = "kubernetes"
  }
}
