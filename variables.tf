variable "resource_group_name" {
  description = "The name of the resource group in which to create the App Configuration"
  type        = string
}

variable "location" {
  type    = string
  default = "uksouth"
}

variable "namespace" {
  type        = string
  default     = ""
  description = "Namespace, which could be an organization name or abbreviation, e.g. 'eg' or 'cp'"
}

variable "costcode" {
  type        = string
  description = "Name of theDWP PRJ number (obtained from the project portfolio in TechNow)"
  default     = ""
}

variable "owner" {
  type        = string
  description = "Name of the project or sqaud within the PDU which manages the resource. May be a persons name or email also"
  default     = ""
}


variable "application" {
  type        = string
  description = "Application to which the s3 bucket relates"
  default     = ""
}

variable "attribute" {
  type        = string
  description = "An attribute of the s3 bucket that makes it unique"
  default     = ""
}

variable "environment" {
  type        = string
  description = "Environment into which resource is deployed"
  default     = ""
}

variable "tags" {
  description = "A mapping of tags to assign to the resource."
  type        = map(string)
  default     = {}
}

variable "name" {
  description = "Name of the App Configuration store. 5-50 chars, alphanumerics and hyphens, globally unique."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9-]{5,50}$", var.name))
    error_message = "name must be 5-50 characters and contain only letters, numbers and hyphens."
  }
}

variable "sku" {
  description = "SKU of the store: free, developer, standard or premium."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["free", "developer", "standard", "premium"], lower(var.sku))
    error_message = "sku must be one of: free, developer, standard, premium."
  }
}

variable "local_auth_enabled" {
  description = "Allow access keys (connection strings). Set false to force Entra ID (RBAC) only."
  type        = bool
  default     = true
}

variable "public_network_access" {
  description = "Public network access: Enabled, Disabled, or null to let Azure decide (Disabled automatically when a private endpoint exists)."
  type        = string
  default     = null

  validation {
    condition     = var.public_network_access == null || contains(["Enabled", "Disabled"], coalesce(var.public_network_access, "Enabled"))
    error_message = "public_network_access must be Enabled, Disabled or null."
  }
}

variable "purge_protection_enabled" {
  description = "Enable purge protection. Ignored on the free SKU. Cannot be disabled once enabled."
  type        = bool
  default     = false
}

variable "soft_delete_retention_days" {
  description = "Days deleted stores are retained (1-7). Ignored on the free SKU."
  type        = number
  default     = 7

  validation {
    condition     = var.soft_delete_retention_days >= 1 && var.soft_delete_retention_days <= 7
    error_message = "soft_delete_retention_days must be between 1 and 7."
  }
}

variable "data_plane_proxy_authentication_mode" {
  description = "How ARM data-plane proxy requests are authorised: Local or Pass-through."
  type        = string
  default     = "Local"

  validation {
    condition     = contains(["Local", "Pass-through"], var.data_plane_proxy_authentication_mode)
    error_message = "data_plane_proxy_authentication_mode must be Local or Pass-through."
  }
}

variable "data_plane_proxy_private_link_delegation_enabled" {
  description = "Allow ARM data-plane proxy requests to reach a store with public access disabled (private link delegation)."
  type        = bool
  default     = false
}

variable "identity" {
  description = <<-EOT
    Managed identity for the store. null = none.
    type: SystemAssigned, UserAssigned or "SystemAssigned, UserAssigned".
    identity_ids: user-assigned identity resource IDs (required for UserAssigned).
  EOT
  type = object({
    type         = string
    identity_ids = optional(list(string))
  })
  default = null

  validation {
    condition = var.identity == null || contains(
      ["SystemAssigned", "UserAssigned", "SystemAssigned, UserAssigned"],
      try(var.identity.type, "")
    )
    error_message = "identity.type must be SystemAssigned, UserAssigned or \"SystemAssigned, UserAssigned\"."
  }
}

variable "encryption" {
  description = <<-EOT
    Customer-managed key encryption. null = Microsoft-managed keys.
    key_vault_key_identifier: Key Vault key URI.
    identity_client_id: client ID of the user-assigned identity with get/wrapKey/unwrapKey on the key.
  EOT
  type = object({
    key_vault_key_identifier = optional(string)
    identity_client_id       = optional(string)
  })
  default = null
}

variable "replicas" {
  description = "Geo-replicas (standard/premium SKU). Each needs a unique name and a location different from the store."
  type = list(object({
    name     = string
    location = string
  }))
  default = []
}

variable "assign_data_owner_to_current_principal" {
  description = "Grant 'App Configuration Data Owner' to the principal running Terraform so it can write keys/feature flags."
  type        = bool
  default     = true
}

variable "role_assignments" {
  description = "Role assignments scoped to the store, keyed by an arbitrary name."
  type = map(object({
    role_definition_name                   = string
    principal_id                           = string
    principal_type                         = optional(string)
    description                            = optional(string)
    condition                              = optional(string)
    condition_version                      = optional(string)
    skip_service_principal_aad_check       = optional(bool, false)
    delegated_managed_identity_resource_id = optional(string)
  }))
  default = {}
}

variable "app_config_private_endpoint" {
  description = "Private endpoints to attach to the App Configuration store."
  type = list(object({
    resource_group_name  = string
    subnet_id            = string
    private_dns_zone_ids = list(string)
  }))
  default = []
}

variable "keys" {
  description = "Key-value pairs to create in the store. The map key is the App Configuration key name (e.g. \"App:EnvironmentName\")."
  type = map(object({
    label               = optional(string)
    type                = optional(string, "kv")
    content_type        = optional(string)
    value               = optional(string)
    vault_key_reference = optional(string)
    locked              = optional(bool, false)
    tags                = optional(map(string), {})
  }))
  default = {}
}

variable "feature_flags" {
  description = "Feature flags to create in the store. The map key is used as the resource identifier; set 'name' to override the actual flag name (required when the key is a composite like 'STE01/my-flag')."
  type = map(object({
    name                    = optional(string)
    key                     = optional(string)
    label                   = optional(string)
    description             = optional(string)
    enabled                 = optional(bool, true)
    locked                  = optional(bool, false)
    percentage_filter_value = optional(number)
    tags                    = optional(map(string), {})
    targeting_filter = optional(object({
      default_rollout_percentage = number
      users                      = optional(list(string), [])
      groups = optional(list(object({
        name               = string
        rollout_percentage = number
      })), [])
    }))
    timewindow_filter = optional(object({
      start = optional(string)
      end   = optional(string)
    }))
  }))
  default = {}
}
