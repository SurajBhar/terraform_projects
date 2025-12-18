locals {
  env         = lower(var.environment)
  name_prefix = "${var.resource_name_prefix}-${local.env}"

  tags = {
    environment = local.env
    managed_by  = "terraform"
  }

  vm_size_by_env = {
    dev   = "Standard_B1s"
    stage = "Standard_B2s"
    prod  = "Standard_B2ms"
  }

  vmss_sku = lookup(local.vm_size_by_env, local.env, "Standard_B1s")

  # NSG rules via dynamic blocks:
  # - allow only Azure Load Balancer to reach VMSS on 80
  # - deny everything else inbound
  nsg_rules = [
  # Health probes (and platform-related LB traffic)
  {
    name                       = "Allow-HTTP-From-AzureLoadBalancer"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  },

  # Real user traffic arriving via the public LB (source IP = client)
  {
    name                       = "Allow-HTTP-From-Internet"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  },

  # Deny everything else inbound
  {
    name                       = "Deny-All-Inbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  ]

  # “LB rules” list used to generate azurerm_lb_rule via for_each
  lb_rules = [
    {
      name          = "http-80"
      protocol      = "Tcp"
      frontend_port = 80
      backend_port  = 80
    }
  ]
}
