terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# A folder in Azure that holds your resources
resource "azurerm_resource_group" "this" {
  name     = "rg-voting"
  location = "southafricanorth"
}

# The Kubernetes cluster, with one node (4 CPUs, 16 GB)
resource "azurerm_kubernetes_cluster" "this" {
  name                = "aks-voting"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  dns_prefix          = "aks-voting"

  default_node_pool {
    name       = "system"
    node_count = 1
    vm_size    = "Standard_D4s_v5"
  }

  identity {
    type = "SystemAssigned"
  }
}