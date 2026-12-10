variable "location" {
  type    = string
  default = "westeurope"
}

variable "name_prefix" {
  type    = string
  default = "ayaz-etl"
}

variable "resource_group_name" {
  type    = string
  default = "ayaz-etl-rg"
}

variable "storage_account_name" {
  type        = string
  description = "Globally unique, 3-24 lowercase letters and numbers."
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for the Airflow VM. Do not commit a private key."
}
