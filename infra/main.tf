
# Azure Infrastructure
locals {
  common_tags = {
    Team        = var.team
    Environment = var.environment
    Project     = "ParcelPoint"
  }
}

# 1. Virtual network

resource "azurerm_virtual_network" "parcelpoint_vnet" {
  name                = "vnet-parcelpoint-team30"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = local.common_tags
}

# 2. Subnet

resource "azurerm_subnet" "parcelpoint_subnet" {
  name                 = "subnet-parcelpoint-team30"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.parcelpoint_vnet.name

  address_prefixes = ["10.0.1.0/24"]
}

# 3. Network Security Group

resource "azurerm_network_security_group" "parcelpoint_nsg" {
  name                = "nsg-parcelpoint-team30"
  location            = var.location
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "Allow-SSH-My-IP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_allowed_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Deny-Other-Inbound"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.common_tags
}

# 4. Public IP

resource "azurerm_public_ip" "parcelpoint_public_ip" {
  name                = "pip-parcelpoint-team30"
  location            = var.location
  resource_group_name = var.resource_group_name

  allocation_method = "Static"
  sku               = "Standard"

  tags = local.common_tags
}
# 5. Network Interface

resource "azurerm_network_interface" "parcelpoint_nic" {
  name                = "nic-parcelpoint-team30"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.parcelpoint_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.parcelpoint_public_ip.id
  }

  tags = local.common_tags
}

# 6. Associate NSG with NIC

resource "azurerm_network_interface_security_group_association" "parcelpoint_nsg_association" {
  network_interface_id      = azurerm_network_interface.parcelpoint_nic.id
  network_security_group_id = azurerm_network_security_group.parcelpoint_nsg.id
}

# 7. Ubuntu Linux VM

resource "azurerm_linux_virtual_machine" "parcelpoint_vm" {
  name                = "vm-parcelpoint-team30"
  computer_name       = "parcelpointvm"
  resource_group_name = var.resource_group_name
  location            = var.location

  size           = var.vm_size
  admin_username = var.admin_username

  network_interface_ids = [
    azurerm_network_interface.parcelpoint_nic.id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    name                 = "disk-parcelpoint-team30"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  identity {
    type = "UserAssigned"

    identity_ids = [
      var.vm_identity_id
    ]
  }

  tags = local.common_tags

  depends_on = [
    azurerm_network_interface_security_group_association.parcelpoint_nsg_association
  ]
}
