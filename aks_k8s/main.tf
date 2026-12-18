locals {
  aks_atrib = {
    dns_prefix   = "k8s-${var.group_name}-dns"
    cluster_name = "k8s-${var.group_name}"
    law_prefix   = "${var.group_name}-law"
  }
}

locals {
  aks_extended_tags = merge(var.resource_tags, local.aks_atrib)
}

data "azurerm_client_config" "current" {}

resource "azurerm_kubernetes_cluster" "k8s" {
  #checkov:skip=CKV_AZURE_226:Ephemeral OS disk is not supported by all VM sizes; VM size is caller-supplied
  #checkov:skip=CKV_AZURE_227:EncryptionAtHost feature not enabled on this subscription
  #checkov:skip=CKV_AZURE_6:API server authorized IP ranges not required for development environment
  #checkov:skip=CKV_AZURE_115:Private cluster not required for development environment
  #checkov:skip=CKV_AZURE_117:Disk encryption set exceeds development budget
  #checkov:skip=CKV_AZURE_168:Minimum 50 pods per node exceeds development scaling budget
  #checkov:skip=CKV_AZURE_170:Paid/Standard SKU exceeds development budget
  #checkov:skip=CKV2_AZURE_29:Azure CNI requires network architecture changes beyond development scope
  #checkov:skip=CKV_AZURE_141:Local admin account is enabled for Terraform
  name                = local.aks_atrib["cluster_name"]
  location            = var.group_location
  resource_group_name = var.group_name
  tags                = local.aks_extended_tags

  # If this is not set, the latest recommended version will be used    
  kubernetes_version = var.aks_version

  dns_prefix          = local.aks_atrib["dns_prefix"]
  oidc_issuer_enabled = true

  # local_account_disabled must be false for kube_admin_config (cert-based
  # admin kubeconfig) to be populated. Downstream stacks that authenticate
  # via client_certificate / client_key rely on those outputs.
  local_account_disabled    = false
  automatic_upgrade_channel = var.automatic_upgrade_channel
  node_os_upgrade_channel   = var.node_os_upgrade_channel
  azure_policy_enabled      = true

  # This breaks access to the logs
  # linux_profile {
  #     admin_username = "ubuntu"

  #     ssh_key {
  #         key_data = "${file(var.ssh_public_key)}"
  #     }
  # }

  default_node_pool {
    name            = "agentpool"
    node_count      = var.agent_count
    vm_size         = var.agent_sku
    os_disk_size_gb = 60
    # In production the default pool is reserved for critical system addons;
    # user workloads go on the secondary pool. In development there is no
    # secondary pool (see k8s-node-pool.tf), so user pods must be allowed
    # on the default pool — otherwise they Pend forever on the
    # CriticalAddonsOnly taint.
    only_critical_addons_enabled = var.resource_tags["environment"] != "development"
    temporary_name_for_rotation  = "tmpagent"
    node_labels = {
      "category" = "primary"
    }
    upgrade_settings {
      drain_timeout_in_minutes      = null
      max_surge                     = "10%"
      node_soak_duration_in_minutes = null
    }
  }

  service_principal {
    client_id     = var.client_id
    client_secret = var.client_secret
  }

  azure_active_directory_role_based_access_control {
    tenant_id          = data.azurerm_client_config.current.tenant_id
    azure_rbac_enabled = true
  }

  network_profile {
    network_plugin = "kubenet"
    network_policy = "calico"
  }

  oms_agent {
    log_analytics_workspace_id      = azurerm_log_analytics_workspace.law.id
    msi_auth_for_monitoring_enabled = false
  }

  key_vault_secrets_provider {
    secret_rotation_enabled = true
  }
}

resource "azurerm_network_security_rule" "allow_https_outbound" {
  name                                       = "allow-https-outbound"
  priority                                   = 100
  direction                                  = "Outbound"
  access                                     = "Allow"
  protocol                                   = "Tcp"
  source_port_range                          = "*"
  destination_port_range                     = "443"
  source_address_prefix                      = "*"
  destination_address_prefix                 = "*"
  network_security_group_name                = data.azurerm_resources.k8s_network_security_group.resources.0.name
  resource_group_name                        = azurerm_kubernetes_cluster.k8s.node_resource_group
  destination_address_prefixes               = null
  destination_application_security_group_ids = null
  destination_port_ranges                    = null
  source_address_prefixes                    = null
  source_application_security_group_ids      = null
  source_port_ranges                         = null
}

# Grant the "Azure Kubernetes Service RBAC Cluster Admin" role to each supplied
# AAD principal (user / group / service principal). Required because the
# cluster is created with azure_rbac_enabled = true, so being a subscription
# owner is not sufficient to list namespaces etc. via kubectl.
#
# admin_object_ids is a map(string) so callers can supply apply-time values
# (e.g. a group created in the same plan) - for_each on a list/set rejects
# unknown values because it can't build the instance keys at plan time.
resource "azurerm_role_assignment" "aks_rbac_cluster_admin" {
  for_each             = var.admin_object_ids
  scope                = azurerm_kubernetes_cluster.k8s.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = each.value
}