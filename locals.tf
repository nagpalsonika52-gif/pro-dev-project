
locals {
  environments = {
    prod = {
      environment = "Production"
      region      = "us-east-1"
    }

    dev = {
      environment = "Development"
      region      = "ap-south-1"
    }
  }

  current_environment = local.environments[terraform.workspace]

  region      = local.current_environment.region
  environment = local.current_environment.environment
}


