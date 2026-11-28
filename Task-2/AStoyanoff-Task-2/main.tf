terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.15.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "bazar" {
  name     = "rg-softunibazar-${var.name_suffix}"
  location = var.location
}

resource "azurerm_service_plan" "bazar" {
  name                = "plan-softunibazar-${var.name_suffix}"
  resource_group_name = azurerm_resource_group.bazar.name
  location            = azurerm_resource_group.bazar.location
  os_type             = "Linux"
  sku_name            = "B1"
}

resource "azurerm_mssql_server" "bazar" {
  name                         = "sql-softunibazar-${var.name_suffix}"
  resource_group_name          = azurerm_resource_group.bazar.name
  location                     = azurerm_resource_group.bazar.location
  version                      = "12.0"
  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password
  minimum_tls_version          = "1.2"
}

resource "azurerm_mssql_database" "bazar" {
  name                 = "SoftUniBazar"
  server_id            = azurerm_mssql_server.bazar.id
  sku_name             = "Basic"
  storage_account_type = "Local"
}

resource "azurerm_mssql_firewall_rule" "bazar" {
  name             = "AllowAllWindowsAzureIps"
  server_id        = azurerm_mssql_server.bazar.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

resource "azurerm_linux_web_app" "bazar" {
  name                                           = "bazar-${var.name_suffix}"
  resource_group_name                            = azurerm_resource_group.bazar.name
  location                                       = azurerm_service_plan.bazar.location
  service_plan_id                                = azurerm_service_plan.bazar.id
  https_only                                     = true
  webdeploy_publish_basic_authentication_enabled = false

  site_config {
    always_on        = false
    app_command_line = "dotnet /home/site/wwwroot/SoftUniBazar.dll"

    application_stack {
      dotnet_version = "10.0"
    }
  }

  app_settings = {
    ApplyDatabaseMigrations = "true"
  }

  connection_string {
    name  = "DefaultConnection"
    type  = "SQLAzure"
    value = "Server=tcp:${azurerm_mssql_server.bazar.fully_qualified_domain_name},1433;Database=${azurerm_mssql_database.bazar.name};User ID=${var.sql_admin_login};Password='${replace(var.sql_admin_password, "'", "''")}';Encrypt=True;TrustServerCertificate=False;"
  }

  depends_on = [azurerm_mssql_firewall_rule.bazar]
}