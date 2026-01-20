resource "azurerm_cosmosdb_account" "this" {
  for_each = var.config

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  offer_type          = "Standard"
  kind                = each.value.api == "mongo" ? "MongoDB" : "GlobalDocumentDB"

  free_tier_enabled = lookup(each.value, "free_tier", false)
  automatic_failover_enabled = lookup(each.value, "auto_failover", false)

  consistency_policy {
    consistency_level = each.value.consistency.level
  }

  dynamic "capabilities" {
    for_each = each.value.api == "mongo" ? ["EnableMongo"] : []
    content {
      name = capabilities.value
    }
  }

  dynamic "geo_location" {
    for_each = each.value.geo_locations
    content {
      location          = geo_location.value.location
      failover_priority = geo_location.value.priority
    }
  }

  tags = each.value.tags
}
resource "azurerm_cosmosdb_mongo_database" "this" {
  for_each = {
    for k, v in var.config :
    k => v.mongo_db if v.api == "mongo"
  }

  name                = each.value.mongo_db.name
  resource_group_name = each.value.resource_group_name
  account_name        = azurerm_cosmosdb_account.this[each.key].name
}
resource "azurerm_cosmosdb_mongo_collection" "this" {
  for_each = {
    for item in local.mongo_collections :
    item.key => item
  }

  name                = each.value.collection.name
  database_name       = var.config[each.value.account_key].mongo_db.name
  resource_group_name = var.config[each.value.account_key].resource_group_name
  account_name        = azurerm_cosmosdb_account.this[each.value.account_key].name
  shard_key           = each.value.collection.shard_key
}

locals {
  mongo_collections = flatten([
    for acc_key, acc in var.config : [
      for col in acc.mongo_db.collections : {
        key        = "${acc_key}-${col.name}"
        account_key = acc_key
        collection  = col
      }
    ]
    if acc.api == "mongo" && acc.mongo_db != null
  ])
}

