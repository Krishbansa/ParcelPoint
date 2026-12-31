variable "resource_group_name" {
  description = "Existing Azure resource group"
  type        = string
}

variable "location" {
  description = "Approved Azure region"
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID"
  type        = string
}

variable "vm_size" {
  description = "Approved Azure VM size"
  type        = string
}

variable "admin_username" {
  description = "Linux VM administrator username"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "Approved SSH public key"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "Approved SSH source CIDR"
  type        = string
}

variable "vm_identity_id" {
  description = "Trainer-provided managed identity resource ID"
  type        = string
}

variable "team" {
  description = "Team or participant identifier"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}