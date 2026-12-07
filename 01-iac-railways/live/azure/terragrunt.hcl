# 01-iac-railways/live/aws/terragrunt.hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  # Aponta para a pasta infra/ que está no mesmo nível de live/
  source = "../../infra/azure"
}

inputs = {
  environment = get_env("ENVIRONMENT")
}