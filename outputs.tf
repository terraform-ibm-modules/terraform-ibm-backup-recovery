output "registration_token" {
  description = "Registration token used to enroll data source connectors with the BRS connection. Expires in 24 hours. Must be kept secure."
  value       = local.create_registration_token ? try(ibm_backup_recovery_connection_registration_token.registration_token[0].registration_token, null) : null
  sensitive   = true
}

output "tenant_id" {
  description = "BRS tenant ID in the format `<tenant-guid>/`. Required for API calls and agent configuration."
  value       = local.tenant_id
}

output "connection_id" {
  description = "Unique ID of the data source connection. Used to identify the connection in BRS for agent registration and management."
  value       = local.backup_recovery_connection == null ? null : local.backup_recovery_connection.connection_id
  sensitive   = true
}

output "brs_instance_guid" {
  description = "GUID of the BRS instance."
  value       = local.backup_recovery_instance.guid
}

output "brs_instance_crn" {
  description = "CRN of the BRS instance."
  value       = local.backup_recovery_instance.crn
}

output "brs_instance" {
  description = "Details of the BRS instance."
  value       = local.backup_recovery_instance
  sensitive   = true
}
output "connection_name" {
  description = "Name of the data source connection."
  value       = local.backup_recovery_connection == null ? null : local.backup_recovery_connection.connection_name
}

output "resolved_policy_ids" {
  description = "Map of all policy names (both created and looked up) to their IDs."
  value       = local.resolved_policy_ids
}

output "protection_policy_ids" {
  description = "Map of newly created protection policy names to their IDs (does not include pre-existing policies)."
  value       = { for k, v in ibm_backup_recovery_protection_policy.protection_policy : k => v.id }
}

output "brs_instance_dashboard_url" {
  description = "Cluster endpoint URL for the BRS instance. Use this to access the service console."
  value       = local.backup_recovery_instance.extensions["cluster-endpoint"]
}

output "brs_instance_status" {
  description = "Current status of the BRS instance (e.g., active, provisioning, failed)."
  value       = local.backup_recovery_instance.resource_status
}

output "brs_instance_state" {
  description = "Current state of the BRS instance. For example, if the instance is deleted, it will return 'removed'."
  value       = try(local.backup_recovery_instance.state, null)
}

output "k8s_connector_info_list" {
  description = "List of Kubernetes connector metadata entries from BRS (including Helm chart OCI references and tags)."
  value       = try(data.ibm_backup_recovery_connectors_metadata.connectors_metadata.k8s_connector_info_list, [])
}
