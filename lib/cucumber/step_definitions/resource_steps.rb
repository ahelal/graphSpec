# Generic Azure Resource Step Definitions
#
# These step definitions work for any Azure resource type and provide
# common assertions like existence, location, and tags.

# Given steps - Setup resources for testing
Given('an Azure resource group named {string}') do |rg_name|
  @current_resource = azure_resource_group(name: rg_name)
  @resource_name = rg_name
end

Given('an Azure resource group {string}') do |rg_name|
  @current_resource = azure_resource_group(name: rg_name)
  @resource_name = rg_name
end

Given('a resource group named {string}') do |rg_name|
  @current_resource = azure_resource_group(name: rg_name)
  @resource_name = rg_name
end

# Then steps - Assertions
Then('the resource group should exist') do
  expect(@current_resource).to exist
end

Then('it should exist') do
  expect(@current_resource).to exist
end

Then('the resource should exist') do
  expect(@current_resource).to exist
end

Then('it should not exist') do
  expect(@current_resource).not_to exist
end

Then('the resource group should be in region {string}') do |region|
  expect(@current_resource).to be_in_region(region)
end

Then('it should be in region {string}') do |region|
  expect(@current_resource).to be_in_region(region)
end

Then('it should be in the {string} region') do |region|
  expect(@current_resource).to be_in_region(region)
end

Then('the resource group should have tag {string}') do |tag_key|
  expect(@current_resource).to have_tag(tag_key)
end

Then('it should have tag {string}') do |tag_key|
  expect(@current_resource).to have_tag(tag_key)
end

Then('the resource group should have tag {string} with value {string}') do |tag_key, tag_value|
  expect(@current_resource).to have_tag(tag_key, tag_value)
end

Then('it should have tag {string} with value {string}') do |tag_key, tag_value|
  expect(@current_resource).to have_tag(tag_key, tag_value)
end

Then('it should have a tag {string} with value {string}') do |tag_key, tag_value|
  expect(@current_resource).to have_tag(tag_key, tag_value)
end

Then('the resource group name should be {string}') do |expected_name|
  expect(@current_resource.name).to eq(expected_name)
end

Then('its location should be {string}') do |location|
  expect(@current_resource.location).to eq(location)
end

Then('its resource group should be {string}') do |rg_name|
  expect(@current_resource.resource_group).to eq(rg_name)
end
