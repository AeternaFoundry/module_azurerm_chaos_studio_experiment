variable "chaos_studio_experiments" {
  description = <<EOT
Map of chaos_studio_experiments, attributes below
Required:
    - location
    - name
    - resource_group_name
    - selectors (block):
        - chaos_studio_target_ids (required)
        - name (required)
    - steps (block):
        - branch (required, block):
            - actions (required, block):
                - action_type (required)
                - duration (optional)
                - parameters (optional)
                - selector_name (optional)
                - urn (optional)
            - name (required)
        - name (required)
Optional:
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location            = string
    name                = string
    resource_group_name = string
    selectors = list(object({
      chaos_studio_target_ids = list(string)
      name                    = string
    }))
    steps = list(object({
      branch = list(object({
        actions = list(object({
          action_type   = string
          duration      = optional(string)
          parameters    = optional(map(string))
          selector_name = optional(string)
          urn           = optional(string)
        }))
        name = string
      }))
      name = string
    }))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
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
      for k, v in var.chaos_studio_experiments : (
        length(v.selectors) >= 1
      )
    ])
    error_message = "Each selectors list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        length(v.steps) >= 1
      )
    ])
    error_message = "Each steps list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        alltrue([for item in v.steps : (length(item.branch) >= 1)])
      )
    ])
    error_message = "Each branch list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        alltrue([for item in v.steps : (alltrue([for item in item.branch : (length(item.actions) >= 1)]))])
      )
    ])
    error_message = "Each actions list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        alltrue([for item in v.selectors : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        alltrue([for item in v.steps : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        alltrue([for item in v.steps : (alltrue([for item in item.branch : (length(item.name) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        alltrue([for item in v.steps : (alltrue([for item in item.branch : (alltrue([for item in item.actions : (contains(["continuous", "delay", "discrete"], item.action_type))]))]))])
      )
    ])
    error_message = "must be one of: \"continuous\", \"delay\", \"discrete\""
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.chaos_studio_experiments : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

