package main

# --- AWS ---
deny[msg] {
    resource := input.resource_changes[_]
    resource.type == "aws_iam_policy"
    resource.change.after != null
    policy_str := object.get(resource.change.after, "policy", "{}")
    policy_doc := json.unmarshal(policy_str)
    statement := policy_doc.Statement[_]
    statement.Action == "*"
    msg := sprintf("❌ [%s] IAM Policy com permissão total (Action: '*') (AWS).", [resource.address])
}

deny[msg] {
    resource := input.resource_changes[_]
    resource.type == "aws_iam_policy"
    resource.change.after != null
    policy_str := object.get(resource.change.after, "policy", "{}")
    policy_doc := json.unmarshal(policy_str)
    statement := policy_doc.Statement[_]
    action := statement.Action[_]
    action == "*"
    msg := sprintf("❌ [%s] IAM Policy com permissão total (Action: '*') (AWS).", [resource.address])
}

# --- GCP ---
deny[msg] {
    resource := input.resource_changes[_]
    resource.type == "google_storage_bucket_iam_member"
    resource.change.after != null
    object.get(resource.change.after, "role", "") == "roles/storage.admin"
    msg := sprintf("❌ [%s] Role 'roles.storage.admin' é muito permissiva no GCP. Use objectAdmin.", [resource.address])
}

# --- AZURE ---
deny[msg] {
    resource := input.resource_changes[_]
    resource.type == "azurerm_role_assignment"
    resource.change.after != null
    
    role := object.get(resource.change.after, "role_definition_name", "")
    # Em Rego, definimos uma lista e iteramos sobre ela
    privileged_roles := ["Owner", "Contributor"]
    privileged_roles[_] == role
    
    msg := sprintf("❌ [%s] Role Assignment '%s' é muito permissiva no Azure (Least Privilege).", [resource.address, role])
}