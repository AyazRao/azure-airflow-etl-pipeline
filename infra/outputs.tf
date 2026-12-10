output "storage_account_name" {
  value = azurerm_storage_account.retail.name
}

output "airflow_vm_name" {
  value = azurerm_linux_virtual_machine.airflow.name
}
