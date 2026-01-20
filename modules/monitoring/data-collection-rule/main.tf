resource "azurerm_monitor_data_collection_rule" "dcr" {
  name                = "dcr-vm"
  location            = data.azurerm_log_analytics_workspace.law.location
  resource_group_name = data.azurerm_log_analytics_workspace.law.resource_group_name

  destinations {
    log_analytics {
      workspace_resource_id = data.azurerm_log_analytics_workspace.law.id
      name                  = "law-dest"
    }
  }

  data_flow {
    streams      = ["Microsoft-Perf"]
    destinations = ["law-dest"]
  }

  data_sources {
    performance_counter {
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers            = ["\\Processor(_Total)\\% Processor Time"]
      name                          = "perf"
    }
  }
}
