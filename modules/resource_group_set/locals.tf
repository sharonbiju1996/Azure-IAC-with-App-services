locals {
  rg_definitions = {
    network = {
      name      = "rg-${var.environment}-network"
      lock_type = var.environment == "prod" ? "ReadOnly" : null
    }
    security = {
      name      = "rg-${var.environment}-security"
      lock_type = var.environment == "prod" ? "ReadOnly" : null
    }
    app = {
      name      = "rg-${var.environment}-app"
      lock_type = var.environment == "prod" ? "CanNotDelete" : null
    }
    data = {
      name      = "rg-${var.environment}-data"
      lock_type = var.environment == "prod" ? "CanNotDelete" : null
    }
    monitor = {
      name      = "rg-${var.environment}-monitor"
      lock_type = null
    }
  }

  common_tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "terraform"
    tier        = "platform"
  })
}
