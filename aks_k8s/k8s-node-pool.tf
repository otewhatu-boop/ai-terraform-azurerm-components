resource "azurerm_kubernetes_cluster_node_pool" "k8s_node_pool" {
  #checkov:skip=CKV_AZURE_168:Minimum 50 pods per node exceeds development scaling budget
  #checkov:skip=CKV_AZURE_227:EncryptionAtHost feature not enabled on this subscription
  count                 = var.resource_tags["environment"] == "development" ? 0 : 1
  name                  = "secondary"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.k8s.id
  vm_size               = var.pool_sku
  node_count            = var.pool_count
  os_disk_size_gb       = 60
  tags                  = local.aks_extended_tags

  node_labels = {
    "category" = "secondary"
  }

  upgrade_settings {
    drain_timeout_in_minutes      = 0
    max_surge                     = "10%"
    node_soak_duration_in_minutes = 0
  }
}
