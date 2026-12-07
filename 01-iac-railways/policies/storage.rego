package main

# AWS
s3_buckets[name] {
    resource := input.resource_changes[_]
    resource.type == "aws_s3_bucket"
    name := trim_prefix(resource.address, "aws_s3_bucket.")
}

blocked_s3[name] {
    resource := input.resource_changes[_]
    resource.type == "aws_s3_bucket_public_access_block"
    name := trim_prefix(resource.address, "aws_s3_bucket_public_access_block.")
}

deny[msg] {
    bucket := s3_buckets[_]
    not blocked_s3[bucket]
    msg := sprintf("❌ O bucket S3 '%s' foi criado sem o bloqueio de acesso público (AWS).", [bucket])
}

# GCP
gcp_buckets[name] {
    resource := input.resource_changes[_]
    resource.type == "google_storage_bucket"
    name := trim_prefix(resource.address, "google_storage_bucket.")
}

blocked_gcp[name] {
    resource := input.resource_changes[_]
    resource.type == "google_storage_bucket"
    resource.change.after != null
    object.get(resource.change.after, "public_access_prevention", "") == "enforced"
    name := trim_prefix(resource.address, "google_storage_bucket.")
}

deny[msg] {
    bucket := gcp_buckets[_]
    not blocked_gcp[bucket]
    msg := sprintf("❌ O bucket GCP '%s' foi criado sem o bloqueio de acesso público (GCP).", [bucket])
}

# Azure
deny[msg] {
    resource := input.resource_changes[_]
    resource.type == "azurerm_storage_account"
    resource.change.after != null
    object.get(resource.change.after, "allow_nested_items_to_be_public", false) == true
    msg := sprintf("❌ A Storage Account '%s' permite acesso público aninhado (Azure).", [resource.address])
}