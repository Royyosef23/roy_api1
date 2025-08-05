variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "roy-devops-learning-rg"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "East US"  # Cheapest region - verify pricing
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "roy-weather-aks"
}

variable "node_count" {
  description = "Initial number of nodes in the node pool"
  type        = number
  default     = 1  # Only 1 node to minimize costs
}

variable "vm_size" {
  description = "Size of the VM - COST CRITICAL!"
  type        = string
  default     = "Standard_B1s"  # 1vCPU, 1GB RAM - ~$10-12/month
  
  validation {
    condition = contains(["Standard_B1s", "Standard_B1ms"], var.vm_size)
    error_message = "Only B1s or B1ms allowed to prevent cost overruns!"
  }
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "weather-api"
}

variable "owner" {
  description = "Owner of the resources"
  type        = string
  default     = "roy"
}

# Cost control variables
variable "max_node_count" {
  description = "Maximum nodes allowed (cost safety)"
  type        = number
  default     = 1
  
  validation {
    condition = var.max_node_count <= 2
    error_message = "Maximum 2 nodes allowed to prevent cost overruns!"
  }
}

variable "enable_auto_scaling" {
  description = "Enable auto scaling (DANGEROUS for costs)"
  type        = bool
  default     = false  # Disabled to prevent unexpected scaling
}
