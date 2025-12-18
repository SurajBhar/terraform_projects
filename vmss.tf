resource "azurerm_orchestrated_virtual_machine_scale_set" "vmss_terraform_tutorial" {
  name                = "${local.name_prefix}-vmss"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku_name  = local.vmss_sku
  instances = var.instance_count
  platform_fault_domain_count = 2     # For zonal deployments, this must be set to 1 / spread instances across 2 or 3 fault domains for better resiliency in a regional (non-zonal) deployment.
  # zones                       = ["2"] # Zones required to lookup zone in the startup script

  user_data_base64 = base64encode(file("user-data.sh"))

  os_profile {
    linux_configuration {
      disable_password_authentication = true
      admin_username                  = var.admin_username
      admin_ssh_key {
        username   = var.admin_username
        public_key = file(var.ssh_public_key_path)
      }
    }
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Premium_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "${local.name_prefix}-nic"
    primary = true

    ip_configuration {
      name                                   = "${local.name_prefix}-ipcfg"
      primary                                = true
      subnet_id                              = azurerm_subnet.app.id
      load_balancer_backend_address_pool_ids = [azurerm_lb_backend_address_pool.bepool.id]
    }
  }

  lifecycle {
    ignore_changes = [instances]
  }
}


