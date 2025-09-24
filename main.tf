#data source for key vault and a key used for customer managed key encryption - primary region
data "azurerm_key_vault" "kv1" {
  name                = var.key_vault_name
  resource_group_name = var.key_vault_resource_group_name
}

data "azurerm_key_vault_key" "cmk1" {
  key_vault_id = data.azurerm_key_vault.kv1.id
  name         = var.key_name
}

#data source for key vault and a key used for customer managed key encryption - paired region
data "azurerm_key_vault" "kv2" {
  count               = var.geo_redundant_backup_enabled ? 1 : 0
  name                = var.key_vault_geo_backup_name
  resource_group_name = var.key_vault_geo_backup_resource_group_name
}

data "azurerm_key_vault_key" "cmk2" {
  count        = var.geo_redundant_backup_enabled ? 1 : 0
  key_vault_id = data.azurerm_key_vault.kv2[0].id
  name         = var.key_name
}


resource "azurerm_user_assigned_identity" "umi" {
  name                = "${var.name}-umi-${replace(lower(var.location), " ", "_")}"
  resource_group_name = var.resource_group_name
  location            = var.location
}

resource "azurerm_user_assigned_identity" "umi2" {
  count               = var.geo_redundant_backup_enabled ? 1 : 0
  name                = "${var.name}-umi-${replace(lower(var.paired_location), " ", "_")}"
  resource_group_name = var.resource_group_name
  location            = var.paired_location
}

resource "azurerm_role_assignment" "umi_kv_role" {
  scope                = data.azurerm_key_vault.kv1.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.umi.principal_id
}

resource "azurerm_role_assignment" "umi_kv_role_geobackup" {
  count                = var.geo_redundant_backup_enabled ? 1 : 0
  scope                = data.azurerm_key_vault.kv2[0].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.umi2[0].principal_id
}

resource "azurerm_postgresql_flexible_server" "server" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku_name            = var.sku_name
  auto_grow_enabled   = var.auto_grow_enabled
  storage_mb          = var.storage_mb
  storage_tier        = var.storage_tier
  version             = var.postgres_version

  # create_mode        
  create_mode = "Default"

  # authentication
  authentication {
    password_auth_enabled         = true
    active_directory_auth_enabled = true
    tenant_id                     = var.tenant_id
  }

  administrator_login    = var.administrator_login
  administrator_password = var.administrator_password

  # backup
  geo_redundant_backup_enabled = var.geo_redundant_backup_enabled
  backup_retention_days        = var.backup_retention_days

  # encryption
  customer_managed_key {
    key_vault_key_id                     = data.azurerm_key_vault_key.cmk1.id
    primary_user_assigned_identity_id    = azurerm_user_assigned_identity.umi.id
    geo_backup_key_vault_key_id          = var.geo_redundant_backup_enabled ? data.azurerm_key_vault_key.cmk2[0].id : null
    geo_backup_user_assigned_identity_id = var.geo_redundant_backup_enabled ? azurerm_user_assigned_identity.umi2[0].id : null
  }

  # HA
  dynamic "high_availability" {
    for_each = var.high_availability_mode == null ? [] : [var.high_availability_mode]
    content {
      mode = high_availability.value
    }
  }

  # identity
  identity {
    type = "UserAssigned"
    identity_ids = concat(
      [azurerm_user_assigned_identity.umi.id],
      var.geo_redundant_backup_enabled ? [azurerm_user_assigned_identity.umi2[0].id] : []
    )

  }

  # maintenance window
  dynamic "maintenance_window" {
    for_each = var.maintenance_window == null ? [] : [var.maintenance_window]
    content {
      day_of_week  = var.maintenance_window.day_of_week
      start_hour   = var.maintenance_window.start_hour
      start_minute = var.maintenance_window.start_minute
    }
  }

  # networking
  public_network_access_enabled = var.public_network_access_enabled

  # private dns 
  private_dns_zone_id = var.private_dns_zone_id

  lifecycle {
    ignore_changes = [tags, zone, high_availability[0].standby_availability_zone]
  }

}
