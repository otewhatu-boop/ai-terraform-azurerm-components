variable "apim_uuid" {
  description = "(Required) Universal unique ID for URL."
}

variable "group_name" {
  description = "(Required) The name of the resource group. Must be unique on your Azure subscription."
}

variable "group_location" {
  description = "(Required) The placement of the resource group."
}

variable "vnet_name" {
  description = "(Required) Virtual Network for placement of API Management instance."
}

variable "node_resource_group" {
  description = "(Required) Automatically Created Resource Group for AKS."
}

variable "resource_tags" {
  description = "Group Policy Aligned Tags applied to all resources, not just group."
  type        = map(string)
}

variable "publisher_name" {
  description = "(Required) User associated with the API Management instance."
}

variable "publisher_email" {
  description = "(Required) User email address associated with the API Management instance."
}

variable "oas_map" {
  description = "(Optional) Ingress definitions based on Open API Specification (OAS)."
}

variable "apim_subnet_id" {
  description = "(Required) Subnet for API Management to be bound to."
}
