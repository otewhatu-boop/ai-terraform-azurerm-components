module "apim_oas" {
  source = "./modules/apim_oas"
  depends_on = [
    azurerm_api_management.apim,
  ]

  api_management_name = local.api_atrib["api_management_name"]
  apim_group_name     = var.group_name
  for_each            = var.oas_map
  api_path            = each.key
  api_environment_url = each.value
}
