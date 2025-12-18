variable "environment" {
  type        = string
  description = "dev | stage | prod"

  validation {
    condition     = contains(["dev", "stage", "prod"], lower(var.environment))
    error_message = "environment must be one of: dev, stage, prod."
  }
}

variable "region" {
  type        = string
  description = "Allowed Azure region"

  validation {
    condition     = contains(["East US", "West Europe", "Southeast Asia"], var.region)
    error_message = "region must be exactly one of: East US, West Europe, Southeast Asia."
  }
}

variable "resource_name_prefix" {
  type        = string
  description = "Prefix for naming resources."
}

variable "instance_count" {
  type        = number
  description = "Initial VMSS instance count."
  default     = 2

  validation {
    condition     = var.instance_count >= 2 && var.instance_count <= 5
    error_message = "instance_count must be between 2 and 5."
  }
}

variable "vnet_address_space" { type = list(string) }
variable "app_subnet_prefixes" { type = list(string) }
variable "mgmt_subnet_prefixes" { type = list(string) }

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key contents (e.g., ssh-ed25519 AAAA...)."
}

variable "ssh_public_key_path" {
  type        = string
  description = "Path to SSH public key file (.pub)."
}

variable "nat_gateway_enabled" {
  type        = bool
  description = "Enable NAT Gateway for stable outbound internet from the app subnet."
  default     = true
}

variable "nat_gateway_zone" {
  type        = string
  description = "Availability zone for NAT Gateway (single zone). Use the same zone as your zonal VMSS, e.g., '1'."
  default     = "2"

  validation {
    condition     = contains(["1", "2", "3"], var.nat_gateway_zone)
    error_message = "nat_gateway_zone must be '1', '2', or '3'."
  }
}

variable "nat_idle_timeout_minutes" {
  type        = number
  description = "NAT Gateway idle timeout in minutes."
  default     = 10
}
