resource "azurerm_resource_group" "sql" {
  name     = var.sql_resource_group_name
  location = var.sql_location
}

resource "azurerm_mssql_server" "sql_server" {
  name                         = var.sql_server_name
  resource_group_name          = azurerm_resource_group.sql.name
  location                     = var.sql_location
  version                      = "12.0"
  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password

  tags = {
    environment = "dev"
  }
}

resource "azurerm_mssql_database" "sql_database" {
  name                        = var.sql_db_name
  server_id                   = azurerm_mssql_server.sql_server.id
  sku_name                    = "GP_S_Gen5_2"
  min_capacity                = 0.5
  max_size_gb                 = 5
  auto_pause_delay_in_minutes = 60
  zone_redundant              = false
}
