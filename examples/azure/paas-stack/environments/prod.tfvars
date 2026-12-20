# Production environment — Premium plan, geo-redundant storage.
# NOTE: replace the app name and storage account name with globally unique
# values you own before applying.
name     = "myapp-prod"
location = "southafricanorth"

sku_name         = "P1v3"
linux_fx_version = "PYTHON|3.12"

storage_account_name = "myappproduploads"

tags = {
  Environment = "prod"
  Project     = "myapp"
  Owner       = "platform-team"
}
