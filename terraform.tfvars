environment          = "dev"
region               = "East US"
resource_name_prefix = "vmssproject"

instance_count = 2

vnet_address_space  = ["10.0.0.0/16"]
app_subnet_prefixes = ["10.0.0.0/20"]
mgmt_subnet_prefixes = ["10.0.16.0/20"]

admin_username = "azureuser"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI...."
ssh_public_key_path = "/Users/manjubudha/.ssh/id_ed25519.pub"

nat_gateway_enabled      = true
nat_gateway_zone         = "2"
nat_idle_timeout_minutes = 10
