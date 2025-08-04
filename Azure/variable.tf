variable "vm_location" {
  default = "westus2"
}

variable "sql_location" {
  default = "westus2"
}

variable "vm_resource_group_name" {
  default = "vm-rg"
}

variable "sql_resource_group_name" {
  default = "sql-rg"
}

variable "admin_username" {
  default = "azureuser"
}

variable "admin_password" {
  default = "Pass!@123"
}

variable "sql_admin_login" {
  default = "vivaan"
}

variable "sql_admin_password" {
  default = "Pass!@123"
}

variable "sql_server_name" {
  default = "vivsqlserver"
}

variable "sql_db_name" {
  default = "bigMartData"
}
