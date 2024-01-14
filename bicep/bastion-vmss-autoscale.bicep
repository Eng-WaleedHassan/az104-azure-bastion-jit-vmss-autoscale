param location string = 'uaenorth'
param bastionSubnetId string
param appSubnetId string
param adminUsername string = 'azopsadmin'
@secure()
param adminPassword string

resource pipBastion 'Microsoft.Network/publicIPAddresses@2023-11-01' = {
  name: 'pip-bastion-prod-01'
  location: location
  sku: { name: 'Standard' }
  properties: { publicIPAllocationMethod: 'Static' }
}

resource bastion 'Microsoft.Network/bastionHosts@2023-11-01' = {
  name: 'bas-prod-mena-01'
  location: location
  sku: { name: 'Standard' }
  properties: {
    enableTunneling: true
    enableShareableLink: false
    ipConfigurations: [{
      name: 'IpConf'
      properties: {
        subnet: { id: bastionSubnetId }
        publicIPAddress: { id: pipBastion.id }
      }
    }]
  }
}

resource vmss 'Microsoft.Compute/virtualMachineScaleSets@2023-09-01' = {
  name: 'vmss-erp-app-01'
  location: location
  zones: ['1', '2', '3']
  sku: { name: 'Standard_D4s_v5', tier: 'Standard', capacity: 2 }
  properties: {
    upgradePolicy: { mode: 'Automatic' }
    virtualMachineProfile: {
      osProfile: { computerNamePrefix: 'erpapp', adminUsername: adminUsername, adminPassword: adminPassword }
      storageProfile: {
        imageReference: { publisher: 'MicrosoftWindowsServer', offer: 'WindowsServer', sku: '2022-datacenter-azure-edition', version: 'latest' }
      }
      networkProfile: {
        networkInterfaceConfigurations: [{
          name: 'nic-erp'
          properties: {
            primary: true
            ipConfigurations: [{ name: 'ipcfg', properties: { subnet: { id: appSubnetId } } }]
          }
        }]
      }
    }
  }
}
