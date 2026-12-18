data "azurerm_resources" "k8s_virtual_network" {
  resource_group_name = azurerm_kubernetes_cluster.k8s.node_resource_group
  type                = "Microsoft.Network/virtualNetworks"
}

# https://stackoverflow.com/questions/53601223/terraform-specify-network-security-group-rules-when-creating-an-aks-cluster-usi
data "azurerm_resources" "k8s_network_security_group" {
  resource_group_name = azurerm_kubernetes_cluster.k8s.node_resource_group
  type                = "Microsoft.Network/networkSecurityGroups"
}

data "azurerm_subnet" "k8s_subnet" {
  name                 = "aks-subnet"
  virtual_network_name = data.azurerm_resources.k8s_virtual_network.resources.0.name
  resource_group_name  = azurerm_kubernetes_cluster.k8s.node_resource_group
}
