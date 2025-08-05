# Minimal cost configuration for Terraform
# Target: Under $20/month total

# Basic settings
resource_group_name = "roy-weather-minimal-rg"
location           = "East US"  # Cheapest region
environment        = "learning"

# Ultra-minimal VM configuration
vm_size            = "Standard_B1s"  # 1vCPU, 1GB RAM - cheapest option
node_count         = 1               # Only 1 node
max_node_count     = 1               # Hard limit to prevent scaling
enable_auto_scaling = false          # DISABLED for cost control

# Cost optimization flags
enable_monitoring     = true   # Use free Log Analytics
enable_premium_ssd    = false  # Use Standard_LRS only
enable_availability_zones = false  # No AZ premium costs
enable_application_gateway = false  # Use basic load balancer

# Resource limits
max_pods_per_node = 30  # Default minimum
disk_size_gb     = 30   # Minimum allowed

# Tags for cost tracking
project_tags = {
  Project     = "weather-api-learning"
  Environment = "dev"
  Owner      = "roy"
  CostCenter = "personal"
  MaxBudget  = "25-usd-monthly"
  AutoDelete = "after-learning"
}
