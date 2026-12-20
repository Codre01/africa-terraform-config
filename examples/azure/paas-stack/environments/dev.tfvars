# Development environment — Basic plan, burstable storage.
name     = "myapp-dev"
location = "southafricanorth"

sku_name         = "B1"
linux_fx_version = "PYTHON|3.12"

storage_account_name = "myappdevuploads"

tags = {
  Environment = "dev"
  Project     = "myapp"
  Owner       = "platform-team"
}
