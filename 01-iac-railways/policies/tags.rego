package main

warn[msg] {
    resource := input.resource_changes[_]
    resource.change.after != null
    not startswith(resource.type, "aws_iam_role")
    not startswith(resource.type, "data.")
    
    tags := object.get(resource.change.after, "tags", null)
    tags != null
    is_object(tags)
    count(tags) > 0
    object.get(tags, "Project", null) == null
    msg := sprintf("⚠️ [%s] Falta a tag 'Project' (AWS/Azure).", [resource.address])
}

warn[msg] {
    resource := input.resource_changes[_]
    resource.change.after != null
    not startswith(resource.type, "google_service_account")
    not startswith(resource.type, "data.")
    
    labels := object.get(resource.change.after, "labels", null)
    labels != null
    is_object(labels)
    count(labels) > 0
    object.get(labels, "project", null) == null
    msg := sprintf("⚠️ [%s] Falta a label 'project' (GCP).", [resource.address])
}