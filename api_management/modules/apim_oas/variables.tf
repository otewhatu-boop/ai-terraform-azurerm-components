variable "api_path" {
  description = "(Required) The context path, e.g. api-name/v1"
}

variable "api_environment_url" {
  description = "(Required) comma separated list of back-end service URLs, e.g. prod=http://10.224.10.10:8000,test=http://10.224.10.11:8000"
}

variable "apim_group_name" {
  description = "(Required) Name of the parent group"
}

variable "api_management_name" {
  description = "(Required) API Management instance name"
}