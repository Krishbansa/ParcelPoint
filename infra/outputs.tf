output "vm_name" {
  description = "ParcelPoint VM name"
  value       = azurerm_linux_virtual_machine.parcelpoint_vm.name
}

output "vm_public_ip" {
  description = "ParcelPoint VM public IP"
  value       = azurerm_public_ip.parcelpoint_public_ip.ip_address
}

output "vm_private_ip" {
  description = "ParcelPoint VM private IP"
  value       = azurerm_network_interface.parcelpoint_nic.private_ip_address
}

output "resource_group_name" {
  description = "Existing Azure resource group"
  value       = var.resource_group_name
}

output "vm_identity_id" {
  description = "Attached managed identity ID"
  value       = var.vm_identity_id
}