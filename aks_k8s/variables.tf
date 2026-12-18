# Azure Subscription Credentials
variable "client_id" {}
variable "client_secret" {}

# Generic Properties
variable "group_name" {}
variable "group_location" {}

# K8S version, Azure has limited historical version support
variable "aks_version" {}

# See also var-secondary-pool.tf
variable "agent_sku" {}
variable "agent_count" {}

# Shared Application Insights
variable "log_analytics_workspace_location" {}
variable "log_analytics_workspace_sku" {}
variable "log_analytics_uuid" {}

# Conditional Pool creation
variable "pool_sku" {}
variable "pool_count" {}

variable "resource_tags" {}

# Azure AD principals to grant the "Azure Kubernetes Service RBAC Cluster
# Admin" role on the cluster scope. Required when azure_rbac_enabled = true,
# otherwise callers get "namespaces is forbidden" from kubectl / the
# kubernetes provider.
#
# Keys must be static (known at plan time) so Terraform can build the
# for_each set; values may be apply-time (e.g. a group's object_id created
# in the caller). Example:
#
#   admin_object_ids = {
#     aks_admins_group = azuread_group.aks_admins.object_id
#   }
variable "admin_object_ids" {
  type    = map(string)
  default = {}
}

# Unattended upgrades are off by default: kubernetes_version is pinned by the
# caller, and Azure-initiated rolling upgrades on short-lived stacks block
# node pool deletion (OperationNotAllowed, Rolling Upgrade in progress) so
# destroy times out. Long-lived environments can opt in, e.g.
#   automatic_upgrade_channel = "stable"
#   node_os_upgrade_channel   = "NodeImage"
variable "automatic_upgrade_channel" {
  type    = string
  default = null
}

variable "node_os_upgrade_channel" {
  type    = string
  default = "None"
}