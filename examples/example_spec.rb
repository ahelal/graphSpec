# Example RSpec test file using graphSpec
#
# This demonstrates various ways to test Azure resources

require_relative 'spec_helper'

# Test a Resource Group
describe azure_resource_group(name: 'production-rg') do
  it { should exist }
  it { should be_in_region('eastus') }
  it { should have_tag('environment', 'production') }
  it { should have_tag('managed-by', 'terraform') }
end

# Test a Storage Account
describe azure_storage_account(name: 'mystorageacct123') do
  it { should exist }
  it { should be_in_resource_group('production-rg') }
  it { should be_in_region('eastus') }
  it { should have_https_only }
  it { should have_public_access_disabled }
end

# Test a Virtual Network
describe azure_virtual_network(name: 'production-vnet', resource_group: 'production-rg') do
  it { should exist }
  it { should be_in_region('eastus') }
  its(:address_space) { should include('10.0.0.0/16') }
end

# Test a Subnet
describe azure_subnet(name: 'default', vnet_name: 'production-vnet', resource_group: 'production-rg') do
  it { should exist }
  its(:address_prefix) { should eq '10.0.1.0/24' }
end

# Test resources by tag
describe 'Resources with environment=production tag' do
  let(:resources) { azure_resources_by_tag('environment', 'production') }
  
  it 'should have at least 5 resources' do
    expect(resources.count).to be >= 5
  end
  
  it 'should all be in eastus region' do
    regions = resources.map { |r| r['location'] }.uniq
    expect(regions).to all(eq('eastus'))
  end
end
