# Staging environment — faster plan, geo-redundant storage.
name     = "myapp-staging"
location = "southafricanorth"

sku_name         = "P0v3"
linux_fx_version = "PYTHON|3.12"

storage_account_name = "myappstaginguploads"

tags = {
  Environment = "staging"
  Project     = "myapp"
  Owner       = "platform-team"
}
