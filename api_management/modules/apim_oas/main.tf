# Split out input variables to component parts "api-name/v1" & "prod=http://10.224.10.10:8000,test=http://10.224.10.11:8000"
locals {
  api_name    = split("/", var.api_path)[0] # "api-name"
  api_version = split("/", var.api_path)[1] # "v1"
  api_key_req = split("/", var.api_path)[2] # True is default
  api_path    = split("/", var.api_path)[3] # "/" for public

  env_parts = split(",", var.api_environment_url) # "prod=http://10.224.10.10:8000" & "test=http://10.224.10.11:8000"
  key_value_map = { for pair in local.env_parts :
    split("=", pair)[0] => split("=", pair)[1]
  }
  # key_value_map = {
  #     key: "prod", value: "http://10.224.10.10:8000"
  #     key: "test", value: "http://10.224.10.11:8000"
  # }
}

# Production uses the base api name, non-production append the environmnet name to api name
resource "azurerm_api_management_api" "apim_oas" {
  for_each            = local.key_value_map
  name                = each.key == "prod" ? local.api_name : "${local.api_name}-${each.key}"
  api_management_name = var.api_management_name
  resource_group_name = var.apim_group_name

  revision              = local.api_version
  display_name          = "${local.api_name}-${each.key}"
  path                  = each.key == "prod" ? local.api_path : "${local.api_name}-${each.key}"
  subscription_required = local.api_key_req == "true" ? true : false
  protocols             = ["https"]
  service_url           = each.value

  import {
    content_format = "openapi"
    content_value = templatefile("api-${local.api_name}.json", {
      var = {
        name = local.api_name
        env  = each.key
      }
    })
  }

}

resource "azurerm_api_management_api_policy" "forwarded_proto" {
  for_each            = local.key_value_map
  api_name            = azurerm_api_management_api.apim_oas[each.key].name
  api_management_name = var.api_management_name
  resource_group_name = var.apim_group_name

  xml_content = <<XML
    <policies>
      <inbound>
        <base />
        <set-header name="X-Forwarded-Proto" exists-action="override">
          <value>https</value>
        </set-header>
      </inbound>
      <backend>
        <base />
      </backend>
      <outbound>
        <base />
      </outbound>
      <on-error>
        <base />
      </on-error>
    </policies>
  XML
}
