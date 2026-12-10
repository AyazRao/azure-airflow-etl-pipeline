# Portfolio sketch for the Airflow VM and the retail storage account.
# Not applied. Fill in your own Azure subscription before terraform apply.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "etl" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_storage_account" "retail" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.etl.name
  location                 = azurerm_resource_group.etl.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "retail" {
  name                  = "retail"
  storage_account_id    = azurerm_storage_account.retail.id
  container_access_type = "private"
}

resource "azurerm_virtual_network" "etl" {
  name                = "${var.name_prefix}-vnet"
  address_space       = ["10.20.0.0/16"]
  location            = azurerm_resource_group.etl.location
  resource_group_name = azurerm_resource_group.etl.name
}

resource "azurerm_subnet" "etl" {
  name                 = "${var.name_prefix}-subnet"
  resource_group_name  = azurerm_resource_group.etl.name
  virtual_network_name = azurerm_virtual_network.etl.name
  address_prefixes     = ["10.20.1.0/24"]
}

resource "azurerm_network_interface" "airflow" {
  name                = "${var.name_prefix}-nic"
  location            = azurerm_resource_group.etl.location
  resource_group_name = azurerm_resource_group.etl.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.etl.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "airflow" {
  name                = "${var.name_prefix}-vm"
  resource_group_name = azurerm_resource_group.etl.name
  location            = azurerm_resource_group.etl.location
  size                = "Standard_B1s"
  admin_username      = var.admin_username

  network_interface_ids = [azurerm_network_interface.airflow.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}
