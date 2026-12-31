variable "machine_learning_workspaces" {
  description = <<EOT
Map of machine_learning_workspaces, attributes below
Required:
    - application_insights_id
    - key_vault_id
    - location
    - name
    - resource_group_name
    - storage_account_id
    - identity (block):
        - identity_ids (optional)
        - type (required)
Optional:
    - container_registry_id
    - description
    - friendly_name
    - high_business_impact
    - image_build_compute_name
    - kind
    - primary_user_assigned_identity
    - public_network_access_enabled
    - service_side_encryption_enabled
    - sku_name
    - storage_account_access_type
    - tags
    - v1_legacy_mode_enabled
    - encryption (block):
        - key_id (required)
        - key_vault_id (required)
        - user_assigned_identity_id (optional)
    - feature_store (block):
        - computer_spark_runtime_version (optional)
        - offline_connection_name (optional)
        - online_connection_name (optional)
    - managed_network (block):
        - isolation_mode (optional)
        - provision_on_creation_enabled (optional)
    - serverless_compute (block):
        - public_ip_enabled (optional)
        - subnet_id (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    application_insights_id         = string
    key_vault_id                    = string
    location                        = string
    name                            = string
    resource_group_name             = string
    storage_account_id              = string
    container_registry_id           = optional(string)
    description                     = optional(string)
    friendly_name                   = optional(string)
    high_business_impact            = optional(bool)
    image_build_compute_name        = optional(string)
    kind                            = optional(string)
    primary_user_assigned_identity  = optional(string)
    public_network_access_enabled   = optional(bool)
    service_side_encryption_enabled = optional(bool)
    sku_name                        = optional(string)
    storage_account_access_type     = optional(string)
    tags                            = optional(map(string))
    v1_legacy_mode_enabled          = optional(bool)
    identity = object({
      identity_ids = optional(set(string))
      type         = string
    })
    encryption = optional(object({
      key_id                    = string
      key_vault_id              = string
      user_assigned_identity_id = optional(string)
    }))
    feature_store = optional(object({
      computer_spark_runtime_version = optional(string)
      offline_connection_name        = optional(string)
      online_connection_name         = optional(string)
    }))
    managed_network = optional(object({
      isolation_mode                = optional(string)
      provision_on_creation_enabled = optional(bool)
    }))
    serverless_compute = optional(object({
      public_ip_enabled = optional(bool)
      subnet_id         = optional(string)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        can(regex("^[a-zA-Z0-9][\\w-]{2,32}$", v.name))
      )
    ])
    error_message = "must be between 3 and 33 characters, and may only include alphanumeric characters and '-'"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        can(regex("^(/[^/]+/[^/]+)+$", v.application_insights_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        can(regex("^(/[^/]+/[^/]+)+$", v.key_vault_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        can(regex("^(/[^/]+/[^/]+)+$", v.storage_account_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type)
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.kind == null || (contains(["Default", "FeatureStore"], v.kind))
      )
    ])
    error_message = "must be one of: \"Default\", \"FeatureStore\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.primary_user_assigned_identity == null || (can(regex("^(/[^/]+/[^/]+)+$", v.primary_user_assigned_identity)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.container_registry_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.container_registry_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.encryption == null || (v.encryption.user_assigned_identity_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.encryption.user_assigned_identity_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.managed_network == null || (v.managed_network.isolation_mode == null || (contains(["AllowInternetOutbound", "AllowOnlyApprovedOutbound", "Disabled"], v.managed_network.isolation_mode)))
      )
    ])
    error_message = "must be one of: \"AllowInternetOutbound\", \"AllowOnlyApprovedOutbound\", \"Disabled\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.sku_name == null || (contains(["Basic"], v.sku_name))
      )
    ])
    error_message = "must be one of: \"Basic\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.storage_account_access_type == null || (contains(["AccessKey", "Identity"], v.storage_account_access_type))
      )
    ])
    error_message = "must be one of: \"AccessKey\", \"Identity\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.serverless_compute == null || (v.serverless_compute.subnet_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.serverless_compute.subnet_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_workspaces : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 6 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

