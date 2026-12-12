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

variable "project_id" {
  type    = string
  default = ""
  validation {
    condition     = length(var.project_id) > 0
    error_message = "Must specify project_id variable."
  }
}

variable "region" {
  type        = string
  description = "GCP region"
  default     = "us-west1"
}

variable "replica_zones" {
  description = "List of zones for read replicas."
  type        = list(any)
  default     = []
}

variable "cluster_name" {
  type    = string
  default = ""
}

variable "tier" {
  type        = string
  description = "Machine tier for MySQL instance."
  default     = "db-n1-standard-1"
}

variable "replica_tier" {
  type        = string
  description = "Machine tier for MySQL replica."
  default     = "db-n1-standard-1"
}

variable "availability_type" {
  type        = string
  description = "Availability tier for MySQL"
  default     = "REGIONAL"
}

variable "ipv4_enabled" {
  type        = bool
  description = "Whether to enable ipv4 for MySQL instance."
  default     = false
}

variable "require_ssl" {
  type        = bool
  description = "Whether to require ssl for MySQL instance."
  default     = true
}

variable "backup_enabled" {
  type        = bool
  description = "Whether to enable backup configuration."
  default     = true
}

variable "binary_log_backup_enabled" {
  type        = bool
  description = "Whether to enable binary log for backup."
  default     = true
}

variable "retained_backups" {
  type        = number
  description = "Number of days of backups to retain."
  default     = 7
}

variable "transaction_log_retention_days" {
  type        = number
  description = "Number of days to retain transaction logs for point-in-time recovery."
  default     = 7
}

variable "network" {
  type    = string
  default = "default"
}

variable "subnetwork" {
  type    = string
  default = "default"
}

variable "instance_name" {
  type        = string
  description = "Name for MySQL instance. If unspecified, will default to '[var.cluster-name]-mysql-[random.suffix]'"
  default     = ""
}

variable "db_name" {
  type        = string
  description = "Name for MySQL database name."
  default     = "trillian"
}

variable "index_db_name" {
  type        = string
  description = "Name for the MySQL database for search indexes."
  default     = "searchindexes"
}

variable "database_version" {
  type        = string
  description = "MySQL database version."
  default     = "MYSQL_5_7"
}

variable "deletion_protection" {
  type        = bool
  description = "Deletion protection for MYSQL database. Must be set to false for `terraform apply` or `terraform destroy` to delete the db."
  default     = true
}

variable "collation" {
  type        = string
  description = "collation setting for database"
  default     = "utf8_general_ci"
}

variable "breakglass_iam_group" {
  type        = string
  description = "name of Cloud IAM group to use for database access in case of emergency"
}

variable "database_flags" {
  type        = map(string)
  description = "configuration flags to set on the MySQL instance"
  default     = {}
}

variable "edition" {
  type        = string
  description = "The edition of the instance, currently either ENTERPRISE or ENTERPRISE_PLUS"
  default     = "ENTERPRISE"
}

variable "data_cache_enabled" {
  type        = bool
  description = "Whether the data cache is enabled for the instance"
  default     = false
}

variable "deny_maintenance_period" {
  type = object({
    end_date   = string
    start_date = string
    time       = string
  })
  description = "Deny maintenance period settings"
  default     = null
}

variable "final_backup_config" {
  type = object({
    enabled        = optional(bool)
    retention_days = optional(number)
  })
  description = "Final backup config settings"
  default     = null
}

variable "maintenance_window" {
  type = object({
    day  = optional(number)
    hour = optional(number)
  })
  description = "Maintenance window settings"
  default     = null
}

variable "blue_green" {
  type = object({
    active_environment           = optional(string)
    target_database_version      = optional(string)
    delete_old_source_on_destroy = optional(bool)
    deployment_name              = optional(string)
  })
  description = "configuration for blue/green deployment"
  default     = null
}
