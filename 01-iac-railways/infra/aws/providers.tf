# infra/aws/providers.tf

provider "aws" {
  alias  = "primary"
  region = var.aws_region_primary

  default_tags {
    tags = {
      Project     = "paranauelabs"
      Environment = var.environment
      ManagedBy   = "IaC Railways"
    }
  }
}

provider "aws" {
  alias  = "secondary"
  region = var.aws_region_secondary

  default_tags {
    tags = {
      Project     = "paranauelabs"
      Environment = var.environment
      ManagedBy   = "IaC Railways"
    }
  }
}