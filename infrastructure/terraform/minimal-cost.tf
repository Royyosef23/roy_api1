# Ultra-Cost-Effective Terraform Configuration
# Target: Under $25/month total cost

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = true
    }
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

# Data sources for cost optimization
data "azurerm_client_config" "current" {}

locals {
  # Cost optimization tags
  cost_tags = {
    Environment   = "learning"
    Project      = "weather-api"
    Owner        = "roy"
    CostCenter   = "personal"
    AutoShutdown = "enabled"
    MaxCost      = "25-usd-month"
  }
}

# Resource Group - Free
resource "azurerm_resource_group" "main" {
  name     = "roy-weather-minimal-rg"
  location = "East US"  # Cheapest region
  
  tags = local.cost_tags
}

# Container Registry - Basic SKU ($5/month)
resource "azurerm_container_registry" "main" {
  name                = "royweatheracr${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.main.name
  location           = azurerm_resource_group.main.location
  sku                = "Basic"  # Cheapest option
  
  # Cost optimizations
  public_network_access_enabled = true
  anonymous_pull_enabled        = false
  data_endpoint_enabled        = false
  
  tags = local.cost_tags
}

# Random suffix for unique naming
resource "random_string" "suffix" {
  length  = 4
  special = false
  upper   = false
}

# Log Analytics - FREE TIER ONLY
resource "azurerm_log_analytics_workspace" "main" {
  name                = "roy-weather-logs-${random_string.suffix.result}"
  location           = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  
  # FREE TIER - 500MB/day limit
  sku               = "Free"
  retention_in_days = 7  # Minimum retention
  
  tags = local.cost_tags
}

# AKS Cluster - ULTRA MINIMAL CONFIGURATION
resource "azurerm_kubernetes_cluster" "main" {
  name                = "roy-weather-aks-${random_string.suffix.result}"
  location           = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  dns_prefix         = "royweather${random_string.suffix.result}"
  
  # Use latest supported version to avoid upgrade costs
  kubernetes_version = "1.27"
  
  # Cost-optimized node pool
  default_node_pool {
    name       = "default"
    node_count = 1  # ONLY 1 NODE
    vm_size    = "Standard_B1s"  # Cheapest: 1vCPU, 1GB RAM (~$7.50/month)
    
    # Cost optimizations
    type                = "VirtualMachineScaleSets"
    availability_zones  = []  # No AZ premium
    enable_auto_scaling = false  # DISABLED to prevent cost surprises
    
    # Cheapest storage
    os_disk_size_gb = 30  # Minimum
    os_disk_type    = "Standard_LRS"  # Cheapest storage
    
    # No premium features
    enable_node_public_ip = false
    max_pods             = 30  # Default
    
    node_labels = {
      "cost-optimized" = "true"
      "environment"    = "learning"
    }
    
    tags = local.cost_tags
  }
  
  # System assigned identity (free)
  identity {
    type = "SystemAssigned"
  }
  
  # Basic networking (cheapest)
  network_profile {
    network_plugin     = "kubenet"  # Basic, free option
    load_balancer_sku  = "basic"    # Free load balancer
    outbound_type      = "loadBalancer"
  }
  
  # Minimal monitoring (use free tier only)
  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  }
  
  # Disable expensive features
  azure_policy_enabled             = false
  http_application_routing_enabled = false
  role_based_access_control_enabled = true
  
  tags = local.cost_tags
}

# ACR integration (free feature)
resource "azurerm_role_assignment" "acr_pull" {
  principal_id                     = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                           = azurerm_container_registry.main.id
  skip_service_principal_aad_check = true
}

# Outputs for cost tracking
output "estimated_monthly_cost" {
  description = "Estimated monthly cost breakdown"
  value = {
    vm_cost        = "~$7.50 (Standard_B1s)"
    acr_cost       = "~$5.00 (Basic SKU)"
    storage_cost   = "~$1.00 (30GB Standard LRS)"
    log_cost       = "$0.00 (Free tier)"
    networking     = "~$3.00 (Public IP + Basic LB)"
    total_estimate = "~$16.50/month"
  }
}

output "cost_control_commands" {
  description = "Commands to control costs"
  value = {
    stop_cluster     = "az aks stop --name ${azurerm_kubernetes_cluster.main.name} --resource-group ${azurerm_resource_group.main.name}"
    start_cluster    = "az aks start --name ${azurerm_kubernetes_cluster.main.name} --resource-group ${azurerm_resource_group.main.name}"
    delete_all       = "az group delete --name ${azurerm_resource_group.main.name} --yes --no-wait"
    check_costs      = "az consumption usage list --top 5"
  }
}

output "connection_info" {
  description = "Commands to connect to resources"
  value = {
    get_credentials = "az aks get-credentials --resource-group ${azurerm_resource_group.main.name} --name ${azurerm_kubernetes_cluster.main.name}"
    acr_login      = "az acr login --name ${azurerm_container_registry.main.name}"
  }
}
