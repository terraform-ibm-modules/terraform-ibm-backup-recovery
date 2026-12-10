########################################################################################################################
# Input variables
########################################################################################################################

variable "ibmcloud_api_key" {
  type        = string
  description = "The IBM Cloud API key used to provision the Backup & Recovery Service resources."
  sensitive   = true
}

variable "provider_visibility" {
  type        = string
  description = "Set the visibility value for the IBM Terraform provider. Supported values are `public`, `private`, `public-and-private`. [Learn more](https://registry.terraform.io/providers/IBM-Cloud/ibm/latest/docs/guides/custom-service-endpoints)."
  default     = "public"
  nullable    = false

  validation {
    condition     = contains(["public", "private", "public-and-private"], var.provider_visibility)
    error_message = "Invalid visibility option. Allowed values are 'public', 'private', or 'public-and-private'."
  }
}

########################################################################################################################
# Backup & Recovery Service instance
########################################################################################################################

variable "existing_brs_instance_crn" {
  type        = string
  description = "The CRN of an existing Backup & Recovery Service instance. If not provided, a new instance is created."
  default     = null
}

variable "instance_name" {
  type        = string
  description = "Name of the Backup & Recovery Service instance. Used only when a new instance is created."
  default     = "brs-instance"
  nullable    = false
}

variable "region" {
  type        = string
  description = "IBM Cloud region where the Backup & Recovery Service instance is located or will be created."
  default     = "us-east"
  nullable    = false
}

variable "resource_group_id" {
  type        = string
  description = "ID of the resource group where the Backup & Recovery Service instance exists or will be created."
}

variable "service_type" {
  type        = string
  description = "The IBM Cloud service name for the Backup & Recovery Service instance. Use the default `backup-recovery` for production. Set to `backup-recovery-tests` to provision against the test environment."
  default     = "backup-recovery"
  nullable    = false

  validation {
    condition     = contains(["backup-recovery", "backup-recovery-tests"], var.service_type)
    error_message = "Invalid service type. Allowed values are \"backup-recovery\" and \"backup-recovery-tests\"."
  }
}

variable "service_endpoints" {
  type        = string
  description = "Types of service endpoints to enable for the Backup & Recovery Service instance. Allowed values: `public`, `private`, `public-and-private`."
  default     = "public"
  nullable    = false

  validation {
    condition     = contains(["public", "private", "public-and-private"], var.service_endpoints)
    error_message = "service_endpoints must be one of: 'public', 'private', 'public-and-private'."
  }
}

variable "endpoint_type" {
  type        = string
  description = "The endpoint type used to connect to the Backup & Recovery Service for data source connection, token, and protection policy operations. Allowed values are `public` or `private`. Use `private` only when the machine running Terraform has access to the IBM Cloud private network."
  default     = "public"
  nullable    = false

  validation {
    condition     = contains(["public", "private"], var.endpoint_type)
    error_message = "endpoint_type must be 'public' or 'private'."
  }
}

variable "parameters_json" {
  type        = string
  description = "Arbitrary parameters as a JSON string to configure the Backup & Recovery Service instance. Currently supported keys are `custom-prov-code` (for development purposes only) and `kms-root-key-crn` (to encrypt the instance with a customer-managed encryption key)."
  default     = null

  validation {
    condition     = var.parameters_json == null || can(jsondecode(var.parameters_json))
    error_message = "parameters_json must be a valid JSON string."
  }
}

variable "resource_tags" {
  type        = list(string)
  description = "Add user resource tags to the Backup & Recovery Service instance to organize, track, and manage costs. [Learn more](https://cloud.ibm.com/docs/account?topic=account-tag&interface=ui#tag-types)."
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for tag in var.resource_tags : can(regex("^[A-Za-z0-9 _\\-.:]{1,128}$", tag))])
    error_message = "Each resource tag must be 128 characters or less and may contain only A-Z, a-z, 0-9, spaces, underscore (_), hyphen (-), period (.), and colon (:)."
  }
}

variable "access_tags" {
  type        = list(string)
  description = "Add existing access management tags to the Backup & Recovery Service instance to manage access. Before you can attach your access management tags, you must create them first. [Learn more](https://cloud.ibm.com/docs/account?topic=account-tag&interface=ui#create-access-console)."
  default     = []
  nullable    = false
}

########################################################################################################################
# Data source connection
########################################################################################################################

variable "connection_name" {
  type        = string
  description = "Name of the data source connection. If `create_new_connection` is `true` (default), a new connection with this name is created. If `false`, an existing connection with this name must exist. Leave as `null` (default) to skip connection creation and registration token generation."
  default     = null
}

variable "create_new_connection" {
  type        = bool
  description = "Whether to create a new data source connection. If `true` (default), a new connection is created using `connection_name`. If `false`, an existing connection that matches `connection_name` is used."
  default     = true
  nullable    = false
}

variable "connection_env_type" {
  type        = string
  description = "Type of the data source connection. Leave as `null` for VPC and VMware data source connections. Required for IKS and Red Hat OpenShift cluster connections. Allowed values are `kIksVpc`, `kIksClassic`, `kRoksVpc`, `kRoksClassic`."
  default     = null

  validation {
    condition     = var.connection_env_type == null || contains(["kIksVpc", "kIksClassic", "kRoksVpc", "kRoksClassic"], var.connection_env_type)
    error_message = "connection_env_type must be one of: 'kIksVpc', 'kIksClassic', 'kRoksVpc', 'kRoksClassic'."
  }
}

variable "token_rotation_hours" {
  type        = number
  description = "Hours between registration token rotations. Must be less than the 24 hour token lifetime. Allowed values are 1 to 23. Set to `null` to disable rotation, so the token is created once and never replaced."
  default     = 20
  nullable    = true

  validation {
    condition     = var.token_rotation_hours == null ? true : (var.token_rotation_hours >= 1 && var.token_rotation_hours <= 23)
    error_message = "token_rotation_hours must be null (rotation disabled) or between 1 and 23."
  }
}

variable "install_required_binaries" {
  type        = bool
  description = "When enabled, a script runs during resource destroy to ensure `jq` is available, and if it is not, downloads it from the public internet and installs it to `/tmp`. Set to `false` to skip this step."
  default     = true
  nullable    = false
}

########################################################################################################################
# Protection policies
########################################################################################################################

variable "policies" {
  description = "A list of protection policies to create or look up. Set `create_new_policy` to `true` (default) to create a new policy with the specified `schedule` and `retention`. Set `create_new_policy` to `false` to reference an existing policy by `name`."
  type = list(object({
    name                      = string
    create_new_policy         = optional(bool, true)
    use_default_backup_target = optional(bool, true)

    # --- primary_backup_target advanced details ---
    primary_backup_target_details = optional(object({
      target_id = number
      tier_settings = optional(list(object({
        cloud_platform = string # AWS, Azure, Google, Oracle
        aws_tiering = optional(object({
          tiers = list(object({ tier_type = string, move_after = number, move_after_unit = string }))
        }))
        azure_tiering = optional(object({
          tiers = list(object({ tier_type = string, move_after = number, move_after_unit = string }))
        }))
        google_tiering = optional(object({
          tiers = list(object({ tier_type = string, move_after = number, move_after_unit = string }))
        }))
        oracle_tiering = optional(object({
          tiers = list(object({ tier_type = string, move_after = number, move_after_unit = string }))
        }))
      })))
    }))

    # --- Standard backup schedule and retention ---
    schedule = optional(object({
      unit            = string
      minute_schedule = optional(object({ frequency = number }))
      hour_schedule   = optional(object({ frequency = number }))
      day_schedule    = optional(object({ frequency = number }))
      week_schedule   = optional(object({ day_of_week = list(string) }))
      month_schedule  = optional(object({ day_of_month = optional(number), day_of_week = optional(list(string)), week_of_month = optional(string) }))
      year_schedule   = optional(object({ day_of_year = string }))
    }))
    retention = optional(object({
      duration         = number
      unit             = string
      data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
    }))

    # --- Bare Metal Recovery (BMR) ---
    bmr = optional(object({
      schedule = optional(object({
        unit            = string
        minute_schedule = optional(object({ frequency = number }))
        hour_schedule   = optional(object({ frequency = number }))
        day_schedule    = optional(object({ frequency = number }))
        week_schedule   = optional(object({ day_of_week = list(string) }))
        month_schedule  = optional(object({ day_of_month = optional(number), day_of_week = optional(list(string)), week_of_month = optional(string) }))
        year_schedule   = optional(object({ day_of_year = string }))
      }))
      retention = object({
        duration         = number
        unit             = string
        data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
      })
    }))

    # --- Continuous Data Protection (CDP) ---
    cdp = optional(object({
      retention = object({
        duration         = number
        unit             = string
        data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
      })
    }))

    # --- Database Log Backup ---
    log = optional(object({
      schedule = object({
        unit            = string
        minute_schedule = optional(object({ frequency = number }))
        hour_schedule   = optional(object({ frequency = number }))
        day_schedule    = optional(object({ frequency = number }))
        week_schedule   = optional(object({ day_of_week = list(string) }))
        month_schedule  = optional(object({ day_of_month = optional(number), day_of_week = optional(list(string)), week_of_month = optional(string) }))
        year_schedule   = optional(object({ day_of_year = string }))
      })
      retention = object({
        duration         = number
        unit             = string
        data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
      })
    }))

    # --- Storage Array Snapshot ---
    storage_array_snapshot = optional(object({
      schedule = object({
        unit            = string
        minute_schedule = optional(object({ frequency = number }))
        hour_schedule   = optional(object({ frequency = number }))
        day_schedule    = optional(object({ frequency = number }))
        week_schedule   = optional(object({ day_of_week = list(string) }))
        month_schedule  = optional(object({ day_of_month = optional(number), day_of_week = optional(list(string)), week_of_month = optional(string) }))
        year_schedule   = optional(object({ day_of_year = string }))
      })
      retention = object({
        duration         = number
        unit             = string
        data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
      })
    }))

    # --- Blackout windows ---
    blackout_window = optional(list(object({
      day = string
      start_time = object({
        hour      = number
        minute    = number
        time_zone = optional(string, "America/New_York")
      })
      end_time = object({
        hour      = number
        minute    = number
        time_zone = optional(string, "America/New_York")
      })
    })))

    # --- Run timeouts (prevent hung backup jobs) ---
    run_timeouts = optional(list(object({
      timeout_mins = number
      backup_type  = optional(string, "kRegular")
    })))

    # --- Extended retention (keep certain snapshots longer) ---
    extended_retention = optional(list(object({
      schedule = object({
        unit      = string
        frequency = number
      })
      retention = object({
        duration = number
        unit     = string
        data_lock_config = optional(object({
          mode                           = string
          unit                           = string
          duration                       = number
          enable_worm_on_external_target = optional(bool, false)
        }))
      })
      run_type  = optional(string, "Regular")
      config_id = optional(string)
    })))

    # --- Cascaded Targets Config ---
    cascaded_targets_config = optional(object({
      source_cluster_id = number
      remote_targets = list(object({
        archival_targets = optional(list(object({
          target_id           = number
          backup_run_type     = optional(string)
          config_id           = optional(string)
          copy_on_run_success = optional(bool)
          schedule = object({
            unit      = string
            frequency = optional(number)
          })
          retention = object({
            duration         = number
            unit             = string
            data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
          })
          extended_retention = optional(list(object({
            schedule = object({
              unit      = string
              frequency = number
            })
            retention = object({
              duration         = number
              unit             = string
              data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
            })
            run_type  = optional(string, "Regular")
            config_id = optional(string)
          })))
        })))
        cloud_spin_targets = optional(list(object({
          target = object({
            id = optional(number)
          })
          backup_run_type     = optional(string)
          config_id           = optional(string)
          copy_on_run_success = optional(bool)
          schedule = object({
            unit      = string
            frequency = optional(number)
          })
          retention = object({
            duration         = number
            unit             = string
            data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
          })
          log_retention = optional(object({
            duration         = number
            unit             = string
            data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
          }))
          run_timeouts = optional(list(object({
            timeout_mins = optional(number)
            backup_type  = optional(string)
          })))
        })))
        replication_targets = optional(list(object({
          target_type         = string
          backup_run_type     = optional(string)
          config_id           = optional(string)
          copy_on_run_success = optional(bool)
          schedule = object({
            unit      = string
            frequency = optional(number)
          })
          retention = object({
            duration         = number
            unit             = string
            data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
          })
          log_retention = optional(object({
            duration         = number
            unit             = string
            data_lock_config = optional(object({ mode = string, unit = string, duration = number, enable_worm_on_external_target = optional(bool, false) }))
          }))
          run_timeouts = optional(list(object({
            timeout_mins = optional(number)
            backup_type  = optional(string)
          })))
          aws_target_config = optional(object({
            region    = number
            source_id = number
          }))
          azure_target_config = optional(object({
            resource_group = optional(number)
            source_id      = number
          }))
          remote_target_config = optional(object({
            cluster_id = number
          }))
        })))
      }))
    }))
  }))
  default = [{
    name = "basic-policy"
    schedule = {
      unit         = "Days"
      day_schedule = { frequency = 1 }
    }
    retention = {
      duration = 2
      unit     = "Days"
    }
  }]

  # 1. Structural Validation
  validation {
    condition = alltrue([
      for p in var.policies : (
        p.create_new_policy == false ||
        (p.schedule != null && p.retention != null)
      )
    ])
    error_message = "When create_new_policy is true, both schedule and retention are required."
  }

  # 2. Unit Enumerations (Registry Constraint: "Allowable values: Days, Weeks, Months, Years")
  validation {
    condition = alltrue([
      for p in var.policies : p.retention == null ? true :
      contains(["Days", "Weeks", "Months", "Years"], p.retention.unit)
    ])
    error_message = "Retention unit must be one of: Days, Weeks, Months, Years."
  }

  # 3. Frequency Minimums (Registry/Cohesity Constraint: Minutes >= 7, Others >= 1)
  validation {
    condition = alltrue([
      for p in var.policies : p.schedule == null ? true : (
        (p.schedule.minute_schedule == null ? true : p.schedule.minute_schedule.frequency >= 7) &&
        (p.schedule.hour_schedule == null ? true : p.schedule.hour_schedule.frequency >= 1) &&
        (p.schedule.day_schedule == null ? true : p.schedule.day_schedule.frequency >= 1)
      )
    ])
    error_message = "Invalid frequency: Minutes must be >= 7. Hours and Days must be >= 1."
  }

  # 4. Data Lock (WORM) Modes (Registry Constraint: "Compliance" or "Administrative")
  validation {
    condition = alltrue([
      for p in var.policies : (
        p.retention == null ? true : (
          p.retention.data_lock_config == null ? true :
          contains(["Compliance", "Administrative"], p.retention.data_lock_config.mode)
        )
      )
    ])
    error_message = "Data lock mode must be 'Compliance' or 'Administrative'."
  }

  # 5. Blackout Window Weekdays (Registry Constraint: Proper case day names)
  validation {
    condition = alltrue([
      for p in var.policies : p.blackout_window == null ? true : alltrue([
        for bw in p.blackout_window :
        contains(["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"], bw.day)
      ])
    ])
    error_message = "Blackout window 'day' must be the full weekday name (e.g., 'Monday')."
  }

  # 6. Run Timeouts Backup Types (Registry Constraint: kRegular, kFull, kLog, kSystem)
  validation {
    condition = alltrue([
      for p in var.policies : p.run_timeouts == null ? true : alltrue([
        for rt in p.run_timeouts :
        contains(["kRegular", "kFull", "kLog", "kSystem", "kHydrateCDP", "kStorageArraySnapshot"], rt.backup_type)
      ])
    ])
    error_message = "Invalid backup_type in run_timeouts. Allowed: kRegular, kFull, kLog, kSystem, kHydrateCDP, kStorageArraySnapshot."
  }

  # 7. Tiering Platform Cross-Check
  # Ensures user doesn't provide azure_tiering when cloud_platform is "AWS"
  validation {
    condition = alltrue([
      for p in var.policies : (
        p.primary_backup_target_details == null ? true : (
          p.primary_backup_target_details.tier_settings == null ? true : alltrue([
            for ts in p.primary_backup_target_details.tier_settings : (
              (ts.cloud_platform == "AWS" ? ts.aws_tiering != null : true) &&
              (ts.cloud_platform == "Azure" ? ts.azure_tiering != null : true) &&
              (ts.cloud_platform == "Oracle" ? ts.oracle_tiering != null : true) &&
              (ts.cloud_platform == "Google" ? ts.google_tiering != null : true)
            )
          ])
        )
      )
    ])
    error_message = "The tiering configuration block must match the selected cloud_platform (e.g., provide 'aws_tiering' for 'AWS')."
  }
}
