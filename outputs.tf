output "lb_fqdn" {
  value = azurerm_public_ip.pub_ip.fqdn
}

output "lb_public_ip" {
  value = azurerm_public_ip.pub_ip.ip_address
}

output "nat_public_ip" {
  value       = try(azurerm_public_ip.nat_pip[0].ip_address, null)
  description = "Outbound (egress) public IP used by NAT Gateway."
}
