resource_group_name                    = "rg-lab-cpp-appconfigterratest"
name                                   = "appconfig-lab-cpptrt"
vnet_name                              = "vnet-lab-cpp-appconfigterratest"
location                               = "uksouth"
sku                                    = "standard"
public_network_access                  = "Enabled"
assign_data_owner_to_current_principal = true

tags = {
  environment = "nonlive"
  application = "terratest"
  owner       = "EI"
  costcode    = "terratest"
}

keys = {
  "Database:ConnectionString" = {
    label = "terratest"
    type  = "kv"
    value = "Server=test;Database=testdb"
  }
  "Api:Timeout" = {
    label = "terratest"
    type  = "kv"
    value = "30"
  }
}

feature_flags = {
  "dark-mode" = {
    label       = "terratest"
    description = "Enable dark mode UI"
    enabled     = true
  }
  "beta-ui" = {
    label       = "terratest"
    description = "Beta UI experience"
    enabled     = false
  }
}
