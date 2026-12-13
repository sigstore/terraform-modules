/**
 * Copyright 2026 The Sigstore Authors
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

module "project_roles" {
  count = length(var.iam_members_to_roles) > 0 ? 1 : 0

  source               = "../project_roles"
  project_id           = var.project_id
  iam_members_to_roles = var.iam_members_to_roles
}

module "oslogin" {
  source     = "../oslogin"
  project_id = var.project_id

  // Disable module entirely if oslogin is disabled
  count = var.oslogin.enabled ? 1 : 0

  oslogin = var.oslogin
}

module "audit" {
  count = var.enable_audit ? 1 : 0

  source     = "../audit"
  project_id = var.project_id
  log_types  = var.audit_log_types
}

module "timestamp" {
  source = "../timestamp/global"

  project_id = var.project_id

  lb_address_name = "timestamp-global-ext-lb"

  dns_zone_name       = var.dns_zone_name
  dns_domain_name     = var.dns_domain_name
  manage_dns_a_record = var.timestamp_manage_dns_a_record

  enable_cloud_armor         = true
  cloud_armor_policy_name    = "timestamp-service-security-policy-global"
  cloud_armor_rules          = var.timestamp_cloud_armor_rules
  enable_adaptive_protection = true
  enable_ssl_policy          = true
  ssl_policy_name            = "timestamp-ingress-ssl-policy-global"
  min_tls_version            = var.timestamp_min_tls_version

  network_endpoint_group_zones = var.network_endpoint_group_zones
  network_endpoint_group_name  = var.timestamp_network_endpoint_group_name
  backend_service_max_rps      = var.timestamp_backend_service_max_rps

  enable_healthcheck_logging     = var.enable_loadbalancer_logging
  enable_backend_service_logging = var.enable_loadbalancer_logging
}

module "fulcio" {
  source = "../fulcio/global"

  project_id = var.project_id

  lb_address_name = "fulcio-global-ext-lb"

  dns_zone_name       = var.dns_zone_name
  dns_domain_name     = var.dns_domain_name
  manage_dns_a_record = var.fulcio_manage_dns_a_record

  enable_cloud_armor         = true
  cloud_armor_policy_name    = "fulcio-service-security-policy-global"
  cloud_armor_rules          = var.fulcio_cloud_armor_rules
  enable_adaptive_protection = true
  enable_ssl_policy          = true
  ssl_policy_name            = "fulcio-ingress-ssl-policy-global"
  min_tls_version            = var.fulcio_min_tls_version

  network_endpoint_group_zones     = var.network_endpoint_group_zones
  network_endpoint_group_name      = var.fulcio_network_endpoint_group_name
  network_endpoint_group_name_grpc = var.fulcio_network_endpoint_group_name_grpc
  backend_service_max_rps          = var.fulcio_backend_service_max_rps

  enable_healthcheck_logging     = var.enable_loadbalancer_logging
  enable_backend_service_logging = var.enable_loadbalancer_logging
}

module "fulcio_monitoring" {
  source = "../monitoring/fulcio/global"

  project_id               = var.project_id
  fulcio_url               = var.fulcio_url
  uptime_check_period      = var.fulcio_uptime_check_period
  notification_channel_ids = var.notification_channel_ids
}

module "timestamp_monitoring" {
  source = "../monitoring/timestamp/global"

  project_id               = var.project_id
  timestamp_url            = var.timestamp_url
  uptime_check_period      = var.timestamp_uptime_check_period
  notification_channel_ids = var.notification_channel_ids
}

module "rekor_tiles_global" {
  source = "../tiles_tlog/global"

  project_id         = var.project_id
  dns_zone_name      = var.dns_zone_name
  dns_domain_name    = var.dns_domain_name
  dns_subdomain_name = var.rekor_tiles_dns_subdomain_name

  active_http_negs = var.rekor_tiles_http_negs
  active_grpc_negs = var.rekor_tiles_grpc_negs

  http_write_path = "/api/v2/log/entries"
  grpc_write_path = "/dev.sigstore.rekor.v2.Rekor/CreateEntry"

  max_req_content_length             = var.rekor_tiles_max_req_content_length
  max_req_content_length_description = var.rekor_tiles_max_req_content_length_description

  cloud_armor_rules = var.rekor_cloud_armor_rules
  min_tls_version   = var.rekor_tiles_min_tls_version
}

module "rekor_tiles_pqc_global" {
  source = "../tiles_tlog/global"

  project_id         = var.project_id
  dns_zone_name      = var.dns_zone_name
  dns_domain_name    = var.dns_domain_name
  dns_subdomain_name = var.rekor_tiles_pqc_dns_subdomain_name

  active_http_negs = var.rekor_tiles_pqc_http_negs
  active_grpc_negs = var.rekor_tiles_pqc_grpc_negs

  http_write_path = "/api/v2/log/entries"
  grpc_write_path = "/dev.sigstore.rekor.v2.IdentityRekor/CreateEntry"

  max_req_content_length             = var.rekor_tiles_pqc_max_req_content_length
  max_req_content_length_description = var.rekor_tiles_pqc_max_req_content_length_description

  cloud_armor_rules = var.rekor_pqc_cloud_armor_rules
  min_tls_version   = var.rekor_tiles_pqc_min_tls_version
}

module "ctlog_tiles_shared" {
  source = "../tiles_tlog/shared"

  project_id         = var.project_id
  dns_subdomain_name = var.ctlog_tiles_dns_subdomain_name
  min_tls_version    = var.ctlog_tiles_min_tls_version
}

module "monitoring_rekorv2_lb_all" {
  source = "../monitoring/rekorv2/lb"

  project_id               = var.project_id
  project_number           = var.project_number
  active_shards            = var.rekor_tiles_active_shards
  frozen_shards            = var.rekor_tiles_frozen_shards
  notification_channel_ids = var.notification_channel_ids
  create_slos              = var.rekor_tiles_create_slos
  rekor_global_url         = "${var.rekor_tiles_dns_subdomain_name}.${trimsuffix(var.dns_domain_name, ".")}"
  uptime_check_period      = var.rekor_tiles_uptime_check_period
}

module "monitoring_rekor_pqc_lb_all" {
  source = "../monitoring/rekorv2/lb"

  project_id               = var.project_id
  project_number           = var.project_number
  active_shards            = var.rekor_tiles_pqc_active_shards
  frozen_shards            = var.rekor_tiles_pqc_frozen_shards
  notification_channel_ids = var.notification_channel_ids
  create_slos              = var.rekor_tiles_pqc_create_slos
  rekor_global_url         = "${var.rekor_tiles_pqc_dns_subdomain_name}.${trimsuffix(var.dns_domain_name, ".")}"
  uptime_check_period      = var.rekor_tiles_pqc_uptime_check_period
  slo_service_id           = "rekor_pqc_global_lb_view"
  service_display_name     = "Rekor PQC"
}
