resource "random_pet" "lb_hostname" {}

# "azurerm_resource_group" is type of resource
# "rg" is the temporary resource group name inside terraform to access it"s attributes inside the code
resource "azurerm_resource_group" "rg" {
  name     = "${local.name_prefix}-rg"
  location = var.region
  tags     = local.tags
}

resource "azurerm_virtual_network" "test" {
  name                = "${local.name_prefix}-vnet"
  address_space       = var.vnet_address_space
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}

resource "azurerm_subnet" "app" {
  name                 = "${local.name_prefix}-snet-app"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.test.name
  address_prefixes     = var.app_subnet_prefixes
}

resource "azurerm_subnet" "mgmt" {
  name                 = "${local.name_prefix}-snet-mgmt"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.test.name
  address_prefixes     = var.mgmt_subnet_prefixes
}

resource "azurerm_network_security_group" "app_nsg" {
  name                = "${local.name_prefix}-nsg-app"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  dynamic "security_rule" {
    for_each = local.nsg_rules
    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "app_assoc" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app_nsg.id
}

# A public IP address for the load balancer
resource "azurerm_public_ip" "pub_ip" {
  name                = "${local.name_prefix}-pip-lb"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  domain_name_label   = "${azurerm_resource_group.rg.name}-${random_pet.lb_hostname.id}"
  tags                = local.tags
}

resource "azurerm_lb" "lb_example" {
  name                = "${local.name_prefix}-lb"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Standard"
  tags                = local.tags

  # dynamic block
  dynamic "frontend_ip_configuration" {
    for_each = toset(["public-fe"])
    content {
      name                 = frontend_ip_configuration.value
      public_ip_address_id = azurerm_public_ip.pub_ip.id
    }
  }
}

resource "azurerm_lb_backend_address_pool" "bepool" {
  name            = "${local.name_prefix}-bepool"
  loadbalancer_id = azurerm_lb.lb_example.id
}

resource "azurerm_lb_probe" "lb_probe_example" {
  name            = "${local.name_prefix}-probe-http"
  loadbalancer_id = azurerm_lb.lb_example.id
  protocol        = "Http"
  port            = 80
  request_path    = "/"
}

resource "azurerm_lb_rule" "http_rules" {
  for_each = { for r in local.lb_rules : r.name => r }

  name                           = "${local.name_prefix}-${each.value.name}"
  loadbalancer_id                = azurerm_lb.lb_example.id
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  frontend_ip_configuration_name  = "public-fe"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.bepool.id]
  probe_id                       = azurerm_lb_probe.lb_probe_example.id
}
