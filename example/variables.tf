variable "location" {
  type    = string
  default = "uksouth"
}

variable "resource_group_name" {
  description = "The name of the resource group."
  type        = string
  default     = "rg-lab-cpp-appconfigterratest"
}

variable "name" {
  description = "Name of the App Configuration store (5-50 chars, alphanumerics and hyphens, globally unique)."
  type        = string
}

variable "vnet_name" {
  description = "Name of the virtual network created for the private endpoint subnet."
  type        = string
  default     = "vnet-lab-cpp-appconfigterratest"
}

variable "sku" {
  description = "SKU of the store: free, developer, standard, or premium."
  type        = string
  default     = "standard"
}

variable "public_network_access" {
  description = "Public network access: Enabled or Disabled."
  type        = string
  default     = "Enabled"
}

variable "assign_data_owner_to_current_principal" {
  description = "Grant App Configuration Data Owner to the SP running Terraform. Required for data-plane writes (keys, feature flags)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "A mapping of tags to assign to the resource."
  type        = map(string)
  default     = {}
}

variable "keys" {
  description = "Key-value pairs to create in the store."
  type        = map(any)
  default     = {}
}

variable "feature_flags" {
  description = "Feature flags to create in the store."
  type        = map(any)
  default     = {}
}
