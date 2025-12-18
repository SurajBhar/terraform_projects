resource "azurerm_public_ip" "nat_pip" {
  count               = var.nat_gateway_enabled ? 1 : 0
  name                = "${local.name_prefix}-pip-nat"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  # zones = [var.nat_gateway_zone]
  tags                = local.tags
}

resource "azurerm_nat_gateway" "nat" {
  count                   = var.nat_gateway_enabled ? 1 : 0
  name                    = "${local.name_prefix}-natgw"
  location                = azurerm_resource_group.rg.location
  resource_group_name     = azurerm_resource_group.rg.name
  sku_name                = "Standard"
  idle_timeout_in_minutes = var.nat_idle_timeout_minutes

  # NAT gateway supports a single zone; align with VMSS zone for zonal deployments
  # zones = [var.nat_gateway_zone]

  tags = local.tags
}

resource "azurerm_nat_gateway_public_ip_association" "nat_ip_assoc" {
  count                = var.nat_gateway_enabled ? 1 : 0
  nat_gateway_id       = azurerm_nat_gateway.nat[0].id
  public_ip_address_id = azurerm_public_ip.nat_pip[0].id
}

resource "azurerm_subnet_nat_gateway_association" "app_nat_assoc" {
  count         = var.nat_gateway_enabled ? 1 : 0
  subnet_id     = azurerm_subnet.app.id
  nat_gateway_id = azurerm_nat_gateway.nat[0].id
}
