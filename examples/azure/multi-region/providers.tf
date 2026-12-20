# Unlike AWS, the AzureRM provider is not region-bound: resources take their
# location individually, so a single provider serves both regions. Each
# regional stack gets a distinct name prefix so their resource groups do not
# collide within the subscription.
provider "azurerm" {
  features {}
}
