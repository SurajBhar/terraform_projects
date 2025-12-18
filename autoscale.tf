resource "azurerm_monitor_autoscale_setting" "autoscale" {
  name                = "${local.name_prefix}-autoscale"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  target_resource_id  = azurerm_orchestrated_virtual_machine_scale_set.vmss_terraform_tutorial.id
  enabled             = true
  tags                = local.tags

  profile {
    name = "cpu-based"

    capacity {
      default = tostring(var.instance_count)
      minimum = "2"
      maximum = "5"
    }

    # Scale OUT: CPU > 80%
    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_orchestrated_virtual_machine_scale_set.vmss_terraform_tutorial.id
        operator           = "GreaterThan"
        statistic          = "Average"
        time_aggregation   = "Average"
        time_window        = "PT5M"
        time_grain         = "PT1M"
        threshold          = 80
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }

    # Scale IN: CPU < 10%
    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_orchestrated_virtual_machine_scale_set.vmss_terraform_tutorial.id
        operator           = "LessThan"
        statistic          = "Average"
        time_aggregation   = "Average"
        time_window        = "PT5M"
        time_grain         = "PT1M"
        threshold          = 10
      }

      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT10M"
      }
    }
  }
}
