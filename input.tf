variable "name" {
  type        = string
  description = "(Required) The name which should be used for this PostgreSQL Flexible Server."
}

variable "resource_group_name" {
  type        = string
  description = "(Required) The name of the Resource Group where the PostgreSQL Flexible Server should exist."
}

variable "location" {
  type        = string
  description = "(Required) The Azure Region where the PostgreSQL Flexible Server should exist"
}

variable "paired_location" {
  type        = string
  description = "(Optional) The paired Azure Region where the PostgreSQL Flexible Server geo-redundant backup should exist. Required if geo_redundant_backup_enabled is true"
  default     = null
}

variable "sku_name" {
  type        = string
  description = "The SKU Name for the PostgreSQL Flexible Server. The name of the SKU, follows the tier + name pattern (e.g. B_Standard_B1ms, GP_Standard_D2s_v3, MO_Standard_E4s_v3)"
}

variable "auto_grow_enabled" {
  type        = bool
  description = "(Optional) Is the storage auto grow for PostgreSQL Flexible Server enabled?"
  default     = false
}

variable "storage_mb" {
  type        = number
  description = "(Optional) The max storage allowed for the PostgreSQL Flexible Server. Possible values are 32768, 65536, 131072, 262144, 524288, 1048576, 2097152, 4193280, 4194304, 8388608, 16777216 and 33553408."
  default     = 32768
}

variable "storage_tier" {
  type        = string
  description = "(Optional) Storage performance tier (P4..P80)."
  default     = null
  validation {
    condition     = var.storage_tier == null || contains(["P4", "P6", "P10", "P15", "P20", "P30", "P40", "P50", "P60", "P70", "P80"], var.storage_tier)
    error_message = "storage_tier must be one of P4..P80 or null."
  }
}

variable "postgres_version" {
  type        = string
  description = "(Optional) The version of PostgreSQL Flexible Server to use. Possible values are 11,12, 13, 14, 15 and 16. Required when create_mode is Default"
}

# authentication
variable "administrator_login" {
  type        = string
  description = "(Optional) The Administrator login for the PostgreSQL Flexible Server. Required when create_mode is Default and authentication.password_auth_enabled is true"
}

variable "administrator_password" {
  type        = string
  description = "(Optional) The Password associated with the administrator_login for the PostgreSQL Flexible Server."
  sensitive   = true
  default     = null
}

variable "tenant_id" {
  type        = string
  description = "(Optional) The Tenant ID of the Azure Active Directory which is used by the Active Directory authentication. active_directory_auth_enabled must be set to true."
}

# backup
variable "geo_redundant_backup_enabled" {
  type        = bool
  description = " (Optional) Is Geo-Redundant backup enabled on the PostgreSQL Flexible Server. "
  default     = false
}

variable "backup_retention_days" {
  type        = number
  description = "(Optional) The backup retention days for the PostgreSQL Flexible Server. Possible values are between 7 and 35 days."
  default     = 7
}

# encryption
variable "key_vault_name" {
  type        = string
  description = "(Optional) The name of the Key Vault which should be used to encrypt the PostgreSQL Flexible Server with a customer managed key."
}

variable "key_vault_resource_group_name" {
  type        = string
  description = "(Optional) The resource group of the Key Vault which should be used to encrypt the PostgreSQL Flexible Server with a customer managed key."
}

variable "key_vault_geo_backup_name" {
  type        = string
  description = "(Optional) The name of the Key Vault which should be used to encrypt the PostgreSQL Flexible Server with a customer managed key."
  default     = null
}

variable "key_vault_geo_backup_resource_group_name" {
  type        = string
  description = "(Optional) The resource group of the Key Vault which should be used to encrypt the PostgreSQL Flexible Server with a customer managed key."
  default     = null
}

variable "key_name" {
  type        = string
  description = "(Optional) The name of the Key which should be used to encrypt the PostgreSQL Flexible Server with a customer managed key."
}

# ha
variable "high_availability_mode" {
  type        = string
  description = "(Optional) The high availability mode. Possible values: SameZone, ZoneRedundant"
  default     = null

  validation {
    condition     = var.high_availability_mode == null || can(contains(["SameZone", "ZoneRedundant"], var.high_availability_mode))
    error_message = "high_availability_mode must be null, SameZone or ZoneRedundant."
  }
}


# private dns
variable "private_dns_zone_id" {
  type        = string
  description = "(Optional) The ID of the private DNS zone to create the PostgreSQL Flexible Server."
  default     = null
}

# networking
variable "public_network_access_enabled" {
  type        = bool
  description = "(Optional) Specifies whether this PostgreSQL Flexible Server is publicly accessible. "
  default     = false
}

# maintenance
variable "maintenance_window" {
  type = object({
    day_of_week  = number
    start_hour   = number
    start_minute = number
  })
  description = "(Optional) The maintenance window of the PostgreSQL Flexible Server. If not specified, a random one will be assigned."
}
