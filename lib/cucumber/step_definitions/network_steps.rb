# Azure Virtual Network Step Definitions
#
# These step definitions are specific to Azure Virtual Networks and provide
# assertions for network-specific properties like address spaces, subnets, etc.

Given('an Azure virtual network named {string}') do |vnet_name|
  @current_resource = azure_virtual_network(name: vnet_name)
  @resource_name = vnet_name
end

Given('a virtual network named {string}') do |vnet_name|
  @current_resource = azure_virtual_network(name: vnet_name)
  @resource_name = vnet_name
end

Given('an Azure VNet {string}') do |vnet_name|
  @current_resource = azure_virtual_network(name: vnet_name)
  @resource_name = vnet_name
end

Then('the virtual network should exist') do
  expect(@current_resource).to exist
end

Then('it should have address space {string}') do |address_space|
  expect(@current_resource).to have_address_space(address_space)
end

Then('it should have {int} subnets') do |subnet_count|
  expect(@current_resource.subnet_count).to eq(subnet_count)
end

Then('it should have subnet {string}') do |subnet_name|
  expect(@current_resource).to have_subnet(subnet_name)
end

Then('it should have a subnet named {string}') do |subnet_name|
  expect(@current_resource).to have_subnet(subnet_name)
end

Then('DDoS protection should be enabled') do
  expect(@current_resource.ddos_protection_enabled?).to be true
end

Then('it should have DDoS protection enabled') do
  expect(@current_resource.ddos_protection_enabled?).to be true
end

Then('it should have at least {int} subnets') do |min_count|
  expect(@current_resource.subnet_count).to be >= min_count
end

Then('the address spaces should include {string}') do |address_space|
  expect(@current_resource.address_spaces).to include(address_space)
end
