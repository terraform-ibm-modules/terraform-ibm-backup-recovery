##############################################################################
# Outputs
##############################################################################

output "brs_instance_guid" {
  description = "GUID of the Backup & Recovery Service instance."
  value       = module.backup_recovery.brs_instance_guid
}

output "brs_instance_crn" {
  description = "CRN of the Backup & Recovery Service instance."
  value       = module.backup_recovery.brs_instance_crn
}

output "brs_instance_dashboard_url" {
  description = "Cluster endpoint URL for the Backup & Recovery Service instance. Use this to access the service console."
  value       = module.backup_recovery.brs_instance_dashboard_url
}

output "brs_instance_status" {
  description = "Current status of the Backup & Recovery Service instance (for example, active, provisioning, failed)."
  value       = module.backup_recovery.brs_instance_status
}

output "tenant_id" {
  description = "Backup & Recovery Service tenant ID in the format `<tenant-guid>/`. Required for API calls and agent configuration."
  value       = module.backup_recovery.tenant_id
}

output "connection_name" {
  description = "Name of the data source connection. Null when no connection is configured."
  value       = module.backup_recovery.connection_name
}

output "connection_id" {
  description = "Unique ID of the data source connection. Null when no connection is configured."
  value       = module.backup_recovery.connection_id
  sensitive   = true
}

output "registration_token" {
  description = "Registration token used to enroll data source connectors with the connection. Expires in 24 hours and is rotated automatically. Null when no connection is configured. Must be kept secure."
  value       = module.backup_recovery.registration_token
  sensitive   = true
}

output "resolved_policy_ids" {
  description = "Map of all protection policy names (both created and looked up) to their IDs."
  value       = module.backup_recovery.resolved_policy_ids
}

output "protection_policy_ids" {
  description = "Map of newly created protection policy names to their IDs. Does not include pre-existing policies."
  value       = module.backup_recovery.protection_policy_ids
}

output "k8s_connector_info_list" {
  description = "List of Kubernetes connector metadata entries from BRS (including Helm chart OCI references and tags)."
  value       = module.backup_recovery.k8s_connector_info_list
}
