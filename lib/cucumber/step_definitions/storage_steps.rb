# Azure Storage Account Step Definitions
#
# These step definitions are specific to Azure Storage Accounts and provide
# assertions for storage-specific properties like SKU, encryption, etc.

Given('an Azure storage account named {string}') do |account_name|
  @current_resource = azure_storage_account(name: account_name)
  @resource_name = account_name
end

Given('a storage account named {string}') do |account_name|
  @current_resource = azure_storage_account(name: account_name)
  @resource_name = account_name
end

Given('an Azure storage account {string}') do |account_name|
  @current_resource = azure_storage_account(name: account_name)
  @resource_name = account_name
end

Then('the storage account should exist') do
  expect(@current_resource).to exist
end

Then('it should use {string} tier SKU') do |sku_tier|
  expect(@current_resource.sku_tier).to eq(sku_tier)
end

Then('it should be SKU {string}') do |sku|
  expect(@current_resource).to be_sku(sku)
end

Then('it should use a {string} SKU') do |sku|
  expect(@current_resource).to be_sku(sku)
end

Then('encryption should be enabled') do
  expect(@current_resource).to have_encryption_enabled
end

Then('it should have encryption enabled') do
  expect(@current_resource).to have_encryption_enabled
end

Then('HTTPS-only traffic should be enabled') do
  expect(@current_resource.https_only?).to be true
end

Then('it should allow HTTPS-only traffic') do
  expect(@current_resource.https_only?).to be true
end

Then('the SKU tier should be {string}') do |tier|
  expect(@current_resource.sku_tier).to eq(tier)
end

Then('the SKU tier should be one of:') do |table|
  allowed_tiers = table.raw.flatten
  expect(@current_resource.sku_tier).to be_in(allowed_tiers)
end

Then('its SKU tier should be in {string}') do |tiers_list|
  tiers = tiers_list.split(',').map(&:strip)
  expect(@current_resource.sku_tier).to be_in(tiers)
end
