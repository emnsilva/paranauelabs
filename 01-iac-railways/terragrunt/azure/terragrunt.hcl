# 01-iac-railways/terragrunt/azure/terragrunt.hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  # Aponta para a pasta infra/ que está no mesmo nível de terragrunt/
  source = "../../infra/azure"
}

inputs = {
  environment = get_env("ENVIRONMENT")
}