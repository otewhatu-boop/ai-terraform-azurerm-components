
locals {
  api_atrib = {
    api_management_name = "${var.group_name}-apim-${var.apim_uuid}"
  }
}

locals {
  api_extended_tags = merge(var.resource_tags, local.api_atrib)
}

resource "azurerm_api_management" "apim" {
  #checkov:skip=CKV_AZURE_174:Disabling public access on an External-VNet APIM forces resource recreation and subnet deletion; not suitable for development environment
  name                = local.api_atrib["api_management_name"]
  location            = var.group_location
  resource_group_name = var.group_name
  tags                = local.api_extended_tags

  publisher_name       = var.publisher_name
  publisher_email      = var.publisher_email
  virtual_network_type = "External"
  virtual_network_configuration {
    subnet_id = var.apim_subnet_id
  }

  sku_name = "Developer_1"
}

resource "azurerm_api_management_policy" "api_correlation_id" {
  api_management_id = azurerm_api_management.apim.id
  xml_content       = <<XML
    <policies>
      <inbound>
        <set-header name="correlationid" exists-action="skip">
          <value>@{
              return context.RequestId.ToString();
          }</value>
        </set-header>    
      </inbound>
      <backend>
        <forward-request />
      </backend>
      <outbound>
      </outbound>
      <on-error>
      </on-error>
    </policies>
  XML
}
