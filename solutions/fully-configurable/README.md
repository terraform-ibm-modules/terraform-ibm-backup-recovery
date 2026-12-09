# Cloud automation for Backup and Recovery (Fully configurable)

## Overview

This Deployable Architecture (DA) solution provisions an IBM Backup & Recovery Service (BRS) instance, a data source connection, and protection policies. It can also use an existing BRS instance, and it generates a self-rotating registration token that data source connectors use to enroll with the connection.

:exclamation: **Important:** This solution is not intended to be called by other modules because it contains a provider configuration and is not compatible with the `for_each`, `count`, and `depends_on` arguments. For more information, see [Providers Within Modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers).

## Protection policies

The `policies` variable defines backup **schedule**, **retention**, and optional advanced settings for each protection policy. It accepts the same structure as the `policies` input of the [root module](../../README.md).

| Policy style | `create_new_policy` | `schedule` | `retention` | Description |
|--------------|---------------------|------------|-------------|-------------|
| **Existing** | `false` | not used | not used | Look up a pre-existing policy by `name`. |
| **Custom** | `true` | required | required | Create a new policy with a custom schedule and retention. |

Optional advanced attributes include blackout windows, run timeouts, extended retention, immutable (WORM) data locking, and tiering.

### Example

```hcl
[
  {
    name              = "daily-policy"
    create_new_policy = true
    schedule = {
      unit         = "Days"
      day_schedule = { frequency = 1 }
    }
    retention = {
      duration = 30
      unit     = "Days"
    }
  }
]
```
