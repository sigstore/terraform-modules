/**
 * Copyright 2022 The Sigstore Authors
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

/********************************/
/************ GENERAL ***********/
/********************************/

variable "project_id" {
  type = string
  validation {
    condition     = length(var.project_id) > 0
    error_message = "Must specify project_id variable."
  }
}

variable "project_number" {
  type    = string
  default = ""
}

variable "region" {
  description = "The region in which to create the VPC network"
  type        = string
}

/********************************/
/************** DNS *************/
/********************************/

variable "dns_zone_name" {
  description = "Name of DNS Zone object in Google Cloud DNS"
  type        = string
  default     = ""
}

variable "dns_domain_name" {
  description = "Name of DNS domain name in Google Cloud DNS"
  type        = string
  default     = ""
}

/********************************/
/********* LOAD BALANCER ********/
/********************************/

variable "single_region" {
  description = "Whether this module instance is only deployed in one region, and therefore in charge of managing its own IP address and DNS record but not other load balancer resources."
  type        = bool
  default     = true
}

/********************************/
/************ BASTION ***********/
/********************************/

variable "bastion_zone" {
  description = "Bastion zone"
  type        = string
  default     = ""
}

variable "enable_bastion" {
  description = "Whether to create a bastion VM"
  type        = bool
  default     = true
}

variable "bastion_enable_oslogin" {
  description = "Whether to set the oslogin role assignment for the bastion. OSLogin metadata settings at the project level may be managed by another module."
  type        = bool
  default     = false
}

/********************************/
/************** TUF *************/
/********************************/

variable "enable_tuf" {
  description = "Whether to create resources for TUF. Set to false if TUF is using a global bucket and already created by another sigstore module instance."
  type        = bool
  default     = true
}

variable "tuf_region" {
  description = "The region in which to create the TUF bucket"
  type        = string
  default     = ""
}

variable "tuf_bucket" {
  type        = string
  description = "Name of GCS bucket for TUF root."
  default     = ""
}

variable "tuf_bucket_member" {
  type        = string
  description = "User(s) to grant access to the TUF GCS buckets."
  default     = "allUsers"
}

variable "tuf_storage_class" {
  type        = string
  description = "Storage class for TUF bucket."
  default     = "REGIONAL"
}

variable "tuf_signer_service_account_name" {
  type        = string
  description = "TUF signer service account name"
  default     = "tuf-signer"
}

variable "tuf_publisher_service_account_name" {
  type        = string
  description = "TUF publisher service account name"
  default     = "tuf-publisher"
}

variable "tuf_keyring_name" {
  type        = string
  description = "Name of KMS keyring for TUF metadata signing"
  default     = "tuf-keyring"
}

variable "tuf_key_name" {
  type        = string
  description = "Name of KMS key for TUF metadata signing"
  default     = "tuf-key"
}

variable "tuf_key_algorithm" {
  type        = string
  description = "Algorithm for TUF KMS key"
  default     = "EC_SIGN_P256_SHA256"
}

variable "tuf_kms_location" {
  type        = string
  description = "Location of KMS keyring"
  default     = "global"
}

variable "tuf_main_page_suffix" {
  type        = string
  description = "path to tuf bucket's directory index when missing object is treated as potential directories"
  default     = "index.html"
}

/********************************/
/********** MONITORING **********/
/********************************/

variable "monitoring" {
  description = "Monitoring and alerting"
  type = object({
    enabled                          = bool
    fulcio_url                       = string
    rekor_url                        = optional(string, "")
    timestamp_url                    = string
    dex_url                          = string
    tuf_url                          = string
    ctlog_url                        = optional(string, "")
    notification_channel_ids         = list(string)
    timestamp_enabled                = bool
    ctlog_enabled                    = optional(bool, true)
    rekor_enabled                    = optional(bool, true)
    dex_enabled                      = optional(bool, true)
    uptime_check_period              = optional(string, "60s")
    fulcio_check_uptime              = optional(bool, true)
    timestamp_check_uptime           = optional(bool, true)
    cloudsql_enabled                 = optional(bool, true)
    tuf_enabled                      = optional(bool, true)
    fulcio_create_logging_metrics    = optional(bool, true)
    timestamp_create_logging_metrics = optional(bool, true)
  })
  default = {
    enabled                          = false
    fulcio_url                       = "fulcio.example.com"
    rekor_url                        = "rekor.example.com"
    timestamp_url                    = "timestamp.example.com"
    dex_url                          = "oauth2.example.com"
    tuf_url                          = "tuf.example.com"
    ctlog_url                        = "ctlog.example.com"
    notification_channel_ids         = []
    timestamp_enabled                = false
    ctlog_enabled                    = true
    rekor_enabled                    = true
    dex_enabled                      = true
    uptime_check_period              = "60s"
    fulcio_check_uptime              = true
    timestamp_check_uptime           = true
    cloudsql_enabled                 = true
    tuf_enabled                      = true
    fulcio_create_logging_metrics    = true
    timestamp_create_logging_metrics = true
  }
}

variable "enable_k8s_cpu_utilization_alert" {
  type        = string
  description = "whether to enable or disable the K8s CPU utilization alert"
  default     = "true"
}

variable "create_slos" {
  description = "Creates SLOs when true. (Monitoring must be enabled.)"
  type        = bool
  default     = false
}

/********************************/
/************ CLUSTER ***********/
/********************************/

// Optional values that can be overridden or appended to if desired.
variable "cluster_name" {
  description = "The name to give the new Kubernetes cluster."
  type        = string
  default     = "sigstore-staging"
}

variable "service_account_prefix" {
  description = "The prefix of the name of GCP service accounts"
  type        = string
  default     = ""
}

variable "cluster_network_tag" {
  type    = string
  default = ""
}

variable "cluster_autoscaling_enabled" {
  type    = bool
  default = true
}

//  Cluster node pool
variable "initial_node_count" {
  type    = number
  default = 3
}

variable "autoscaling_min_node" {
  type    = number
  default = 1
}

variable "autoscaling_max_node" {
  type    = number
  default = 10
}

variable "autoscaling_scope" {
  type        = string
  description = "The scope of autoscaling min/max node limits: ZONE (per zone) or CLUSTER (total across all zones)."
  default     = "ZONE"

  validation {
    condition     = contains(["ZONE", "CLUSTER"], var.autoscaling_scope)
    error_message = "autoscaling_scope must be either 'ZONE' or 'CLUSTER'."
  }
}

variable "gke_autoscaling_resource_limits_resource_cpu_max" {
  type    = number
  default = 4
}

variable "gke_autoscaling_resource_limits_resource_mem_max" {
  type    = number
  default = 16
}

variable "gke_node_config_machine_type" {
  type    = string
  default = "n2-standard-4"
}

variable "gke_node_config_disk_type" {
  type    = string
  default = "pd-ssd"
}

variable "cluster_monitoring_components" {
  description = "The GKE components exposing metrics. Supported values include: SYSTEM_COMPONENTS, APISERVER, CONTROLLER_MANAGER, SCHEDULER, POD, DAEMONSET, DEPLOYMENT, STATEFULSET, HPA, STORAGE, CADVISOR, and KUBELET. POD is automatically included when monitoring is enabled for the cluster or any active Rekor/CTLog tiles shard (required for kube_pod_status_unschedulable alerts; enables billed Managed Prometheus kube-state-metrics)."
  type        = list(string)
  default     = ["SYSTEM_COMPONENTS"]
}

variable "gke_cluster_security_group" {
  description = "name of Google Group used for GKE Group RBAC; must be gke-security-groups@<yourdomain>"
  type        = string
}

variable "gke_oauth_scopes" {
  description = "OAuth scopes to assign to the cluster node config"
  type        = list(string)
  default     = ["https://www.googleapis.com/auth/cloud-platform"]
}

variable "gke_use_dns_endpoint" {
  description = "Use DNS-based control plane endpoint for GKE cluster"
  type        = bool
  default     = false
}

variable "gke_use_ip_endpoint" {
  description = "Use IP-based control plane endpoint for GKE cluster"
  type        = bool
  default     = true
}

variable "healthcheck_ports" {
  description = "List of ports that a healthcheck must be able to access through the firewall on the cluster."
  type        = list(number)
  default     = []
}

/********************************/
/************ ACCESS ************/
/********************************/

variable "tunnel_accessor_sa" {
  type        = list(string)
  description = "Email of group to give access to the bastion tunnel to"
}

variable "iam_members_to_roles" {
  description = "Map of IAM member (e.g. group:foo@sigstore.dev) to a set of IAM roles (e.g. roles/viewer)"
  type        = map(set(string))
  default     = {}
}

variable "oslogin" {
  type = object({
    enabled          = bool
    enabled_with_2fa = bool
  })
  default = {
    enabled          = false
    enabled_with_2fa = false
  }
  description = "oslogin settings for access to VMs"
}

/********************************/
/************ ARGOCD ************/
/********************************/

variable "github_repo" {
  description = "Github repo for running Github Actions from."
  type        = string
}

/********************************/
/************* MYSQL ************/
/********************************/

variable "enable_mysql" {
  description = "Whether to set up MySQL. Must be true if enable_legacy_ctlog or enable_legacy_rekor are true."
  type        = bool
  default     = true
}

variable "mysql_instance_name" {
  type        = string
  description = "Name for MySQL instance. If unspecified, will default to '[var.cluster-name]-mysql-[random.suffix]'"
  default     = ""
}

variable "mysql_db_name" {
  type        = string
  description = "Name for MySQL database name."
  default     = "trillian"
}

variable "ctlog_mysql_db_name" {
  type        = string
  description = "Name for MySQL database name for ctlog shards."
  default     = "trillian"
}

variable "mysql_db_version" {
  type        = string
  description = "MySQL database version."
  default     = "MYSQL_5_7"
}

variable "mysql_tier" {
  type        = string
  description = "Machine tier for MySQL instance."
  default     = "db-n1-standard-1"
}

variable "mysql_availability_type" {
  type        = string
  description = "Availability tier for MySQL"
  default     = "REGIONAL"
}

variable "mysql_replica_zones" {
  description = "List of zones for read replicas."
  type        = list(any)
  default     = []
}

variable "mysql_replica_tier" {
  type        = string
  description = "Machine tier for MySQL replica."
  default     = "db-n1-standard-1"
}

variable "mysql_ipv4_enabled" {
  type        = bool
  description = "Whether to enable ipv4 for MySQL instance."
  default     = false
}

variable "mysql_require_ssl" {
  type        = bool
  description = "Whether to require ssl for MySQL instance."
  default     = true
}

variable "mysql_backup_enabled" {
  type        = bool
  description = "Whether to enable backup configuration for MySQL instance."
  default     = true
}

variable "mysql_retained_backups" {
  type        = number
  description = "Number of days of backups to retain."
  default     = 7
}

variable "mysql_transaction_log_retention_days" {
  type        = number
  description = "Number of days to retain transaction logs for point-in-time recovery."
  default     = 7
}

variable "mysql_binary_log_backup_enabled" {
  type        = bool
  description = "Whether to enable binary log for backup for MySQL instance."
  default     = true
}

variable "mysql_collation" {
  type        = string
  description = "collation setting for database"
  default     = "utf8_general_ci"
}

variable "standalone_mysqls" {
  type        = list(string)
  description = "Array of Standalone mysql instances to create. Entry should be something like [postfix-1, postfix-2], which would then have 2 independent mysql instances created like <projectid>-<environment>-postfix-1 and  <projectid>-<environment>-postfix-2 Cloud SQL instances. For example running in staging with [rekor-ctlog-2022] would create sigstore-staging-standalone-rekor-ctlog-2022"
  default     = []
}

variable "standalone_mysql_tier" {
  type        = string
  description = "Machine tier for Standalone MySQL instance."
  default     = "db-n1-standard-4"
}

variable "standalone_mysql_ssl" {
  type        = bool
  description = "force connections to the database to use SSL"
  default     = true
}

variable "standalone_mysql_blue_green" {
  type = map(object({
    active_environment           = optional(string)
    target_database_version      = optional(string)
    delete_old_source_on_destroy = optional(bool)
    deployment_name              = string
  }))
  description = "Per-instance configuration for blue/green deployment on standalone MySQL instances, keyed by instance name in standalone_mysqls."
  default     = {}
}

variable "breakglass_sql_iam_group" {
  description = "Cloud IAM Group that should have database access in case of emergency"
  type        = string
  default     = ""
}

variable "mysql_database_flags" {
  type        = map(string)
  description = "configuration flags to set on the MySQL instance"
  default     = {}
}

variable "mysql_rekor_tier" {
  type        = string
  description = "Machine tier for Rekor MySQL instance."
  default     = "db-perf-optimized-N-4"
}

variable "mysql_edition_rekor" {
  type        = string
  description = "The edition of the instance, currently either ENTERPRISE or ENTERPRISE_PLUS"
  default     = "ENTERPRISE"
}

variable "mysql_edition_ctlog" {
  type        = string
  description = "The edition of the instance, currently either ENTERPRISE or ENTERPRISE_PLUS"
  default     = "ENTERPRISE"
}

variable "mysql_data_cache_enabled_rekor" {
  type        = bool
  description = "Whether the data cache is enabled for the instance"
  default     = false
}

variable "mysql_data_cache_enabled_ctlog" {
  type        = bool
  description = "Whether the data cache is enabled for the instance"
  default     = false
}

variable "mysql_deny_maintenance_period" {
  type = object({
    end_date   = string
    start_date = string
    time       = string
  })
  description = "Deny maintenance period settings"
  default     = null
}

variable "mysql_final_backup_config" {
  type = object({
    enabled        = optional(bool)
    retention_days = optional(number)
  })
  description = "Final backup config settings"
  default     = null
}

variable "mysql_maintenance_window" {
  type = object({
    day  = optional(number)
    hour = optional(number)
  })
  description = "Maintenance window settings"
  default     = null
}

variable "mysql_blue_green" {
  type = object({
    active_environment           = optional(string)
    target_database_version      = optional(string)
    delete_old_source_on_destroy = optional(bool)
    deployment_name              = string
  })
  description = "configuration for blue/green deployment"
  default     = null
}

/********************************/
/************ FULCIO ************/
/********************************/

variable "ca_pool_name" {
  description = "Certificate authority pool name"
  type        = string
  default     = "sigstore"
}

variable "ca_name" {
  description = "Certificate authority name"
  type        = string
  default     = "sigstore-authority"
}

variable "ca_type" {
  description = "What kind of CA Fulcio is running and therefore what kind of key to create. Possible values are 'kmsca' or 'tinkca'. Defaults to 'kmsca' which creates an asymmetric signing key. Use 'tinkca' to create a symmetric encryption/decryption key."
  type        = string
  default     = "kmsca"
}

variable "fulcio_keyring_name" {
  type        = string
  description = "Name of Fulcio keyring."
  default     = "fulcio-keyring"
}

variable "fulcio_intermediate_key_name" {
  type        = string
  description = "Name of Fulcio intermediate key."
  default     = "fulcio-intermediate-key"
}

variable "fulcio_enable_cloud_armor" {
  description = "Whether to create a Cloud Armor security policy for Fulcio."
  type        = bool
  default     = false
}

variable "fulcio_cloud_armor_rules" {
  description = "Cloud Armor security policy rules for Fulcio."
  type = list(object({
    action      = string
    priority    = number
    description = optional(string)

    match = object({
      versioned_expr = optional(string)

      config = optional(object({
        src_ip_ranges = list(string)
      }))

      expr = optional(object({
        expression = string
      }))
    })

    rate_limit_options = optional(object({
      enforce_on_key = string
      conform_action = string
      exceed_action  = string
      qpm_rate_limit = number
      interval_sec   = number
    }))

    redirect_options = optional(object({
      type   = string
      target = string
    }))
  }))
  default = []
}

variable "fulcio_enable_adaptive_protection" {
  description = "Whether to enable layer 7 DDoS adaptive protection for Fulcio."
  type        = bool
  default     = true
}

variable "fulcio_enable_ssl_policy" {
  description = "Whether to create a SSL policy for Fulcio."
  type        = bool
  default     = false
}

variable "fulcio_min_tls_version" {
  description = "Minimum TLS version for the Fulcio SSL policy."
  type        = string
  default     = "TLS_1_2"
  validation {
    condition     = contains(["TLS_1_2", "TLS_1_3"], var.fulcio_min_tls_version)
    error_message = "fulcio_min_tls_version must be either TLS_1_2 or TLS_1_3."
  }
}

variable "fulcio_manage_dns_a_record" {
  description = "Whether this module is in charge of managing the DNS A record for Fulcio. This is to enable transitioning from having DNS managed in a single region to managing the same record globally for all regions."
  type        = bool
  default     = true
}

/********************************/
/*********** REKOR v1 ***********/
/********************************/

variable "enable_legacy_rekor" {
  description = "Whether to set up Rekor v1."
  type        = bool
  default     = true
}

variable "attestation_region" {
  description = "The region in which to create the attestation bucket"
  type        = string
  default     = ""
}

variable "attestation_bucket" {
  type        = string
  description = "Name of GCS bucket for attestation."
  default     = ""
}

variable "attestation_storage_class" {
  type        = string
  description = "Storage class for attestation bucket."
  default     = "REGIONAL"
}

variable "rekor_keyring_name" {
  type        = string
  description = "Name of Rekor keyring."
  default     = "rekor-keyring"
}

variable "rekor_key_name" {
  type        = string
  description = "Name of Rekor key."
  default     = "rekor-key"
}

variable "rekor_new_entry_pubsub_consumers" {
  type        = list(string)
  description = "List of IAM principals that can subscribe to events about new entries in the log"
  default     = []
}

/********************************/
/*********** TIMESTAMP **********/
/********************************/

variable "timestamp" {
  type = object({
    enabled = bool
  })
  default = {
    enabled = true
  }
  description = "global enable/disable for timestamp resources"
}

variable "timestamp_keyring_name" {
  type        = string
  description = "Name of Timestamp Authority keyring."
  default     = "timestamp-keyring"
}

variable "timestamp_encryption_key_name" {
  type        = string
  description = "Name of KMS key for encrypting Tink private key for Timestamp Authority."
  default     = "timestamp-key-encryption-key"
}

variable "timestamp_ca_key_name" {
  type        = string
  description = "Name of KMS key for self-signed CA for Timestamp Authority"
  default     = "timestamp-ca-key"
}

variable "timestamp_enable_cloud_armor" {
  description = "Whether to create a Cloud Armor security policy for TSA."
  type        = bool
  default     = false
}

variable "timestamp_cloud_armor_rules" {
  description = "Cloud Armor security policy rules for TSA."
  type = list(object({
    action      = string
    priority    = number
    description = optional(string)

    match = object({
      versioned_expr = optional(string)

      config = optional(object({
        src_ip_ranges = list(string)
      }))

      expr = optional(object({
        expression = string
      }))
    })

    rate_limit_options = optional(object({
      enforce_on_key = string
      conform_action = string
      exceed_action  = string
      qpm_rate_limit = number
      interval_sec   = number
    }))

    redirect_options = optional(object({
      type   = string
      target = string
    }))
  }))
  default = []
}

variable "timestamp_enable_adaptive_protection" {
  description = "Whether to enable layer 7 DDoS adaptive protection for TSA."
  type        = bool
  default     = true
}

variable "timestamp_enable_ssl_policy" {
  description = "Whether to create a SSL policy for TSA."
  type        = bool
  default     = false
}

variable "timestamp_min_tls_version" {
  description = "Minimum TLS version for the TSA SSL policy."
  type        = string
  default     = "TLS_1_2"
  validation {
    condition     = contains(["TLS_1_2", "TLS_1_3"], var.timestamp_min_tls_version)
    error_message = "timestamp_min_tls_version must be either TLS_1_2 or TLS_1_3."
  }
}

variable "timestamp_manage_dns_a_record" {
  description = "Whether this module is in charge of managing the DNS A record for TSA. This is to enable transitioning from having DNS managed in a single region to managing the same record globally for all regions."
  type        = bool
  default     = true
}

/********************************/
/************* CTLOG ************/
/********************************/

variable "enable_legacy_ctlog" {
  description = "Whether to set up the legacy CT log."
  type        = bool
  default     = true
}

variable "ctlog_shards" {
  type = map(object({
    mysql_db_version     = string
    mysql_tier           = string
    instance_name        = optional(string)
    mysql_database_flags = map(string)
    blue_green = optional(object({
      active_environment           = optional(string)
      target_database_version      = optional(string)
      delete_old_source_on_destroy = optional(bool)
      deployment_name              = string
    }))
  }))

  description = "Map of CTLog shards to create. If keys are '2022' and '2023', it would create 2 independent CTLog Cloud MySql instances named sigstore-staging-ctlog-2022 and sigstore-staging-ctlog-2023."
  default     = {}
}

/********************************/
/************ LOGGING ***********/
/********************************/

variable "gcs_logging_enabled" {
  type        = bool
  description = "enable/disable logging of GCS bucket traffic"
  default     = false
}

variable "gcs_logging_bucket" {
  description = "name of GCS bucket where storage logs will be written"
  type        = string
  default     = ""
}

/********************************/
/************* AUDIT ************/
/********************************/

variable "enable_audit" {
  description = "Whether to enable auditing"
  type        = bool
  default     = true
}

variable "audit_log_types" {
  type        = list(string)
  description = "list of audit log types to apply against allServices"
  default     = ["ADMIN_READ", "DATA_READ", "DATA_WRITE"]
}

/********************************/
/************** DEX *************/
/********************************/

variable "enable_dex" {
  description = "Whether to set up Dex."
  type        = bool
  default     = true
}

variable "dex_enable_cloud_armor" {
  description = "Whether to create a Cloud Armor security policy for Dex."
  type        = bool
  default     = false
}

variable "dex_cloud_armor_rules" {
  description = "Cloud Armor security policy rules for Dex."
  type = list(object({
    action      = string
    priority    = number
    description = optional(string)

    match = object({
      versioned_expr = optional(string)

      config = optional(object({
        src_ip_ranges = list(string)
      }))

      expr = optional(object({
        expression = string
      }))
    })

    rate_limit_options = optional(object({
      enforce_on_key = string
      conform_action = string
      exceed_action  = string
      qpm_rate_limit = number
      interval_sec   = number
    }))

    redirect_options = optional(object({
      type   = string
      target = string
    }))
  }))
  default = []
}

variable "dex_enable_adaptive_protection" {
  description = "Whether to enable layer 7 DDoS adaptive protection for Dex."
  type        = bool
  default     = true
}

variable "dex_enable_ssl_policy" {
  description = "Whether to create a SSL policy for Dex."
  type        = bool
  default     = false
}

variable "dex_min_tls_version" {
  description = "Minimum TLS version for the Dex SSL policy."
  type        = string
  default     = "TLS_1_2"
  validation {
    condition     = contains(["TLS_1_2", "TLS_1_3"], var.dex_min_tls_version)
    error_message = "dex_min_tls_version must be either TLS_1_2 or TLS_1_3."
  }
}

/********************************/
/******* REKOR v2 TILES *********/
/********************************/

variable "rekor_tiles_shards" {
  type = map(object({
    cluster_namespace_suffix                       = string
    bucket_name_suffix                             = string
    spanner_processing_units                       = optional(number)
    spanner_instance_name_suffix                   = string
    spanner_instance_display_name_suffix           = string
    network_endpoint_group_http_name_suffix        = string
    network_endpoint_group_grpc_name_suffix        = string
    network_endpoint_group_zones                   = optional(list(string), [])
    rekor_url                                      = optional(string)
    freeze_shard                                   = optional(bool, false)
    lb_backend_turndown                            = optional(bool, false)
    bucket_id_length                               = optional(number, 10)
    spanner_database_sequencer_deletion_protection = optional(bool, true)
    spanner_database_antispam_deletion_protection  = optional(bool, true)
    http_grpc_qpm_rate_limit                       = optional(number, 600)
    max_req_content_length                         = optional(number, 102400)
    max_req_content_length_description             = optional(string, "100KiB")
    keyring_name_suffix                            = optional(string, "rekor-tiles-keyring")
    dns_subdomain_name                             = optional(string, "rekor")
    single_region                                  = optional(bool, true)
    key_name                                       = optional(string, "checkpoint-signer-key-encryption-key")
    spanner_instance_id                            = optional(string)
    enable_monitoring                              = optional(bool, true)
    grpc_write_path                                = optional(string, "/dev.sigstore.rekor.v2.Rekor/CreateEntry")
    use_pqc_global_lb                              = optional(bool, false)
    min_tls_version                                = optional(string, "TLS_1_2")
  }))
  description = "Map of Rekor shards to dynamically instantiate"
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.rekor_tiles_shards :
      length("${k}-${v.spanner_instance_name_suffix}") >= 2 && length("${k}-${v.spanner_instance_name_suffix}") <= 36
    ])
    error_message = "Spanner instance name ('<shard_name>-<spanner_instance_name_suffix>') must be between 2 and 36 characters."
  }

  validation {
    condition = alltrue([
      for k, v in var.rekor_tiles_shards :
      length("${k}-${v.spanner_instance_display_name_suffix}") >= 4 && length("${k}-${v.spanner_instance_display_name_suffix}") <= 30
    ])
    error_message = "Spanner instance display name ('<shard_name>-<spanner_instance_display_name_suffix>') must be between 4 and 30 characters."
  }

  validation {
    condition = alltrue([
      for k, v in var.rekor_tiles_shards :
      length("${k}-${v.bucket_name_suffix}") + (v.bucket_id_length > 0 ? 1 + (v.bucket_id_length * 2) : 0) <= 63
    ])
    error_message = "GCS bucket name ('<shard_name>-<bucket_name_suffix>' plus random suffix) cannot exceed 63 characters."
  }

  validation {
    condition = alltrue([
      for k, v in var.rekor_tiles_shards : (
        length("${replace("${k}-${v.dns_subdomain_name}", ".", "-")}-${var.cluster_name}-gce-ext-lb") <= 63 &&
        length("${replace("${k}-${v.dns_subdomain_name}", ".", "-")}-k8s-grpc-neg-backend-service") <= 63 &&
        (!v.single_region || length("${k}-${v.dns_subdomain_name}-k8s-http-grpc-security-policy") <= 63)
      )
    ])
    error_message = "Generated Compute Engine LB resource names for each shard in rekor_tiles_shards cannot exceed 63 characters."
  }

  validation {
    condition = alltrue([
      for k, v in var.rekor_tiles_shards :
      contains(["TLS_1_2", "TLS_1_3"], v.min_tls_version)
    ])
    error_message = "min_tls_version for each shard in rekor_tiles_shards must be either TLS_1_2 or TLS_1_3."
  }
}

variable "rekor_cloud_armor_rules" {
  description = "Additional Cloud Armor security policy rules for Rekor v2."
  type = list(object({
    action      = string
    priority    = number
    description = optional(string)

    match = object({
      versioned_expr = optional(string)

      config = optional(object({
        src_ip_ranges = list(string)
      }))

      expr = optional(object({
        expression = string
      }))
    })

    rate_limit_options = optional(object({
      enforce_on_key = string
      conform_action = string
      exceed_action  = string
      qpm_rate_limit = number
      interval_sec   = number
    }))

    redirect_options = optional(object({
      type   = string
      target = string
    }))
  }))
  default = []
}

variable "rekor_pqc_cloud_armor_rules" {
  description = "Additional Cloud Armor security policy rules for Rekor PQC."
  type = list(object({
    action      = string
    priority    = number
    description = optional(string)

    match = object({
      versioned_expr = optional(string)

      config = optional(object({
        src_ip_ranges = list(string)
      }))

      expr = optional(object({
        expression = string
      }))
    })

    rate_limit_options = optional(object({
      enforce_on_key = string
      conform_action = string
      exceed_action  = string
      qpm_rate_limit = number
      interval_sec   = number
    }))

    redirect_options = optional(object({
      type   = string
      target = string
    }))
  }))
  default = []
}

variable "ctlog_tiles_shards" {
  type = map(object({
    cluster_namespace_suffix                       = string
    bucket_name_suffix                             = string
    spanner_processing_units                       = optional(number)
    spanner_instance_name_suffix                   = string
    spanner_instance_display_name_suffix           = string
    network_endpoint_group_http_name_suffix        = string
    network_endpoint_group_grpc_name_suffix        = optional(string)
    network_endpoint_group_zones                   = optional(list(string), [])
    ctlog_url                                      = optional(string)
    freeze_shard                                   = optional(bool, false)
    lb_backend_turndown                            = optional(bool, false)
    bucket_id_length                               = optional(number, 10)
    spanner_database_sequencer_deletion_protection = optional(bool, true)
    spanner_database_antispam_deletion_protection  = optional(bool, true)
    http_grpc_qpm_rate_limit                       = optional(number, 600)
    max_req_content_length                         = optional(number, 102400)
    max_req_content_length_description             = optional(string, "100KiB")
    dns_subdomain_name                             = optional(string, "ctfe")
    single_region                                  = optional(bool, true)
    spanner_instance_id                            = optional(string)
    enable_monitoring                              = optional(bool, true)
    min_tls_version                                = optional(string, "TLS_1_2")
  }))
  description = "Map of CTLog shards to dynamically instantiate"
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.ctlog_tiles_shards :
      contains(["TLS_1_2", "TLS_1_3"], v.min_tls_version)
    ])
    error_message = "min_tls_version for each shard in ctlog_tiles_shards must be either TLS_1_2 or TLS_1_3."
  }
}

/********************************/
/**** SHARD GLOBAL RESOURCES ****/
/********************************/

variable "rekor_http_health_check_id" {
  type        = string
  description = "Global Rekor HTTP Health Check ID"
  default     = null
}

variable "rekor_grpc_health_check_id" {
  type        = string
  description = "Global Rekor gRPC Health Check ID"
  default     = null
}

variable "rekor_security_policy_id" {
  type        = string
  description = "Global Rekor Security Policy ID"
  default     = null
}

variable "rekor_bucket_security_policy_id" {
  type        = string
  description = "Global Rekor Bucket Security Policy ID"
  default     = null
}

variable "rekor_ssl_policy_id" {
  type        = string
  description = "Global Rekor SSL Policy ID"
  default     = null
}

variable "rekor_pqc_http_health_check_id" {
  type        = string
  description = "Global Rekor PQC HTTP Health Check ID"
  default     = null
}

variable "rekor_pqc_grpc_health_check_id" {
  type        = string
  description = "Global Rekor PQC gRPC Health Check ID"
  default     = null
}

variable "rekor_pqc_security_policy_id" {
  type        = string
  description = "Global Rekor PQC Security Policy ID"
  default     = null
}

variable "rekor_pqc_bucket_security_policy_id" {
  type        = string
  description = "Global Rekor PQC Bucket Security Policy ID"
  default     = null
}

variable "rekor_pqc_ssl_policy_id" {
  type        = string
  description = "Global Rekor PQC SSL Policy ID"
  default     = null
}

variable "ctlog_http_health_check_id" {
  type        = string
  description = "Global CTLog HTTP Health Check ID"
  default     = null
}

variable "ctlog_security_policy_id" {
  type        = string
  description = "Global CTLog Security Policy ID"
  default     = null
}

variable "ctlog_bucket_security_policy_id" {
  type        = string
  description = "Global CTLog Bucket Security Policy ID"
  default     = null
}

variable "ctlog_ssl_policy_id" {
  type        = string
  description = "Global CTLog SSL Policy ID"
  default     = null
}

/********************************/
/********** VALIDATION **********/
/********************************/

locals {
  validate_rekor_mysql      = (var.enable_legacy_rekor && var.enable_mysql) || !(var.enable_legacy_rekor || var.enable_mysql)
  validate_ctlog_mysql      = length(var.ctlog_shards) == 0 || (var.enable_legacy_ctlog && var.enable_mysql)
  validate_standalone_mysql = length(var.standalone_mysqls) == 0 || var.enable_mysql
}

resource "null_resource" "check_rekor_requires_mysql" {
  lifecycle {
    precondition {
      condition     = local.validate_rekor_mysql
      error_message = "enable_legacy_rekor=true is only compatible with enable_mysql=true."
    }
  }
}

resource "null_resource" "check_ctlog_requires_mysql" {
  lifecycle {
    precondition {
      condition     = local.validate_ctlog_mysql
      error_message = "ctlog_shards is only compatible with enable_legacy_ctlog=true and enable_mysql=true"
    }
  }
}

resource "null_resource" "check_standalone_mysqls_require_mysql" {
  lifecycle {
    precondition {
      condition     = local.validate_standalone_mysql
      error_message = "standalone_mysqls is only compatible with enable_mysql=true"
    }
  }
}
