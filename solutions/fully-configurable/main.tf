########################################################################################################################
# Backup & Recovery Service (BRS)
########################################################################################################################

module "backup_recovery" {
  source                    = "../.."
  ibmcloud_api_key          = var.ibmcloud_api_key
  region                    = var.region
  resource_group_id         = var.resource_group_id
  existing_brs_instance_crn = var.existing_brs_instance_crn
  instance_name             = var.instance_name
  service_type              = var.service_type
  service_endpoints         = var.service_endpoints
  endpoint_type             = var.endpoint_type
  resource_tags             = var.resource_tags
  access_tags               = var.access_tags
  parameters_json           = var.parameters_json
  connection_name           = var.connection_name
  create_new_connection     = var.create_new_connection
  connection_env_type       = var.connection_env_type
  policies                  = var.policies
  token_rotation_hours      = var.token_rotation_hours
  install_required_binaries = var.install_required_binaries
}
