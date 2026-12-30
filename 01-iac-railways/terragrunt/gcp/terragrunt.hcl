# 01-iac-railways/terragrunt/gcp/terragrunt.hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  # Aponta para a pasta infra/ que está no mesmo nível de terragrunt/
  source = "../../infra/gcp"
}

inputs = {
  environment = get_env("ENVIRONMENT")
}