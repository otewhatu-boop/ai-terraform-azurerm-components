# refer https://azure.microsoft.com/global-infrastructure/services/?products=monitor for log analytics available regions
resource "azurerm_log_analytics_workspace" "law" {
  # The WorkSpace name has to be unique across the whole of azure, not just the current subscription/tenant.
  name                = var.log_analytics_uuid
  location            = var.group_location
  resource_group_name = var.group_name
  sku                 = var.log_analytics_workspace_sku
}

# refer https://azure.microsoft.com/pricing/details/monitor/ for log analytics pricing 
resource "azurerm_log_analytics_solution" "law" {
  solution_name         = "ContainerInsights"
  location              = var.group_location
  resource_group_name   = var.group_name
  workspace_resource_id = azurerm_log_analytics_workspace.law.id
  workspace_name        = azurerm_log_analytics_workspace.law.name

  plan {
    publisher = "Microsoft"
    product   = "OMSGallery/ContainerInsights"
  }
}
