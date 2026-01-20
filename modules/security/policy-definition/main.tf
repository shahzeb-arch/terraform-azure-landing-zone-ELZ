data "azurerm_management_group" "mg" {
    for_each = var.policy_assignments
  name = each.value.management_group_name
}

data "azurerm_policy_definition" "builtin" {
  for_each = var.policy_assignments
  display_name = each.value.policy_display_name
}

resource "azurerm_policy_assignment" "this" {
  for_each = var.policy_assignments

  name                 = each.value.name
  display_name         = each.value.display_name
  description          = each.value.description

  scope                = data.azurerm_management_group.mg.id
  policy_definition_id = data.azurerm_policy_definition.builtin[each.key].id

  parameters = each.value.parameters != null? jsonencode(each.value.parameters): null

  dynamic "identity" {
    for_each = each.value.identity_type != null ? [1] : []
    content {
      type         = each.value.identity_type
      identity_ids = each.value.identity_ids
    }
  }
}
