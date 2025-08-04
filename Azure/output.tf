output "vm_public_ip" {
  description = "Public IP of the Linux VM"
  value       = azurerm_public_ip.public_ip.ip_address
}

output "sql_server_fqdn" {
  description = "SQL Server Fully Qualified Domain Name"
  value       = azurerm_mssql_server.sql_server.fully_qualified_domain_name
}
