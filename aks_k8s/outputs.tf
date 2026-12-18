output "client_key" {
  value     = try(azurerm_kubernetes_cluster.k8s.kube_admin_config.0.client_key, azurerm_kubernetes_cluster.k8s.kube_config.0.client_key)
  sensitive = true
}

output "client_certificate" {
  value     = try(azurerm_kubernetes_cluster.k8s.kube_admin_config.0.client_certificate, azurerm_kubernetes_cluster.k8s.kube_config.0.client_certificate)
  sensitive = true
}

output "cluster_ca_certificate" {
  value     = try(azurerm_kubernetes_cluster.k8s.kube_admin_config.0.cluster_ca_certificate, azurerm_kubernetes_cluster.k8s.kube_config.0.cluster_ca_certificate)
  sensitive = true
}

output "kube_config_raw" {
  value     = try(azurerm_kubernetes_cluster.k8s.kube_admin_config_raw, azurerm_kubernetes_cluster.k8s.kube_config_raw)
  sensitive = true
}

output "host" {
  value     = try(azurerm_kubernetes_cluster.k8s.kube_admin_config.0.host, azurerm_kubernetes_cluster.k8s.kube_config.0.host)
  sensitive = true
}

output "k8s_network_security_group" {
  value = data.azurerm_resources.k8s_network_security_group.resources.0.name
}

output "k8s_virtual_network" {
  value = data.azurerm_resources.k8s_virtual_network.resources.0.name
}

output "node_resource_group" {
  value = azurerm_kubernetes_cluster.k8s.node_resource_group
}
