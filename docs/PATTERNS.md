# GraphSpec Testing Patterns - Quick Reference

Common testing patterns inspired by InSpec for Azure infrastructure.

## Security Baseline Tests

### Storage Account Security
```ruby
describe azure_storage_account(name: 'production-storage') do
  it { should exist }
  it { should be_in_region('eastus') }
  it { should have_encryption_enabled }
  it { should_not have_public_access }
  it { should be_sku('Standard') }
  it { should have_tag('environment', 'production') }
end
```

### Key Vault Compliance
```ruby
describe azure_key_vault(name: 'prod-vault') do
  it { should exist }
  it { should have_soft_delete_enabled }
  it { should have_purge_protection }
  it { should have_rbac_authorization }
  it { should_not have_public_access }
  its(:sku_name) { should be_in(['standard', 'premium']) }
end
```

### SQL Server Security
```ruby
describe azure_sql_server(name: 'prod-sql') do
  it { should exist }
  it { should_not have_public_access }
  its(:version) { should be_in(['12.0']) }
  its(:location) { should be_in(['eastus', 'eastus2']) }
end
```

## Multi-Region Compliance

### Allowed Regions Check
```ruby
describe azure_resource_group(name: 'my-rg') do
  its(:location) { should be_in(['eastus', 'westus', 'centralus']) }
end

describe azure_storage_account(name: 'mystorage') do
  its(:location) { should be_in(['eastus', 'eastus2']) }
end
```

## Tagging Standards

### Require Specific Tags
```ruby
describe azure_resource_group(name: 'production-rg') do
  it { should have_tag('environment') }
  it { should have_tag('cost-center') }
  it { should have_tag('owner') }
  it { should have_tag('application') }
end
```

### Tag Value Validation
```ruby
describe azure_virtual_network(name: 'hub-vnet') do
  it { should have_tag('environment', 'production') }
  it { should have_tag('managed-by', 'terraform') }
  its(:tags) { should include('data-classification') }
end
```

## Network Configuration

### Virtual Network Requirements
```ruby
describe azure_virtual_network(name: 'hub-vnet') do
  it { should exist }
  it { should have_subnet('default') }
  it { should have_subnet('GatewaySubnet') }
  
  # CIDR validation
  its(:address_spaces) { should all(match(%r{/16$})) }
  its(:subnet_count) { should be >= 2 }
end
```

### Subnet Configuration
```ruby
describe azure_virtual_network(name: 'spoke-vnet') do
  it 'has properly sized subnets' do
    subject.subnets.each do |subnet|
      expect(subnet['properties']['addressPrefix']).to match(%r{/24$})
    end
  end
end
```

## App Service Best Practices

### Web App Security
```ruby
describe azure_app_service(name: 'production-api') do
  it { should exist }
  it { should have_https_only }
  it { should be_running }
  its(:state) { should eq('Running') }
end
```

## Resource Group Validation

### Resource Count Validation
```ruby
describe azure_resource_group(name: 'production-rg') do
  it { should exist }
  its(:resource_count) { should be > 0 }
  its(:resource_count) { should be <= 50 }
end
```

## SKU Tier Management

### Cost Control - No Premium in Dev
```ruby
describe azure_storage_account(name: 'dev-storage') do
  it { should be_sku('Standard') }
  it { should_not be_sku('Premium') }
end
```

### Performance Requirements - Premium in Prod
```ruby
describe azure_storage_account(name: 'prod-storage') do
  it { should be_sku('Premium') }
end
```

## Comprehensive Resource Test

```ruby
RSpec.describe 'Production Storage Account Compliance' do
  subject { azure_storage_account(name: 'prodstorageacct123') }

  context 'basic requirements' do
    it { should exist }
    it { should be_in_region('eastus') }
    its(:resource_group) { should eq('production-rg') }
  end

  context 'security requirements' do
    it { should have_encryption_enabled }
    it { should_not have_public_access }
  end

  context 'configuration requirements' do
    it { should be_sku('Standard') }
    its(:location) { should be_in(['eastus', 'eastus2', 'centralus']) }
  end

  context 'tagging requirements' do
    it { should have_tag('environment', 'production') }
    it { should have_tag('cost-center') }
    it { should have_tag('data-classification', 'confidential') }
    it { should have_tag('backup-required', 'true') }
  end
end
```

## Testing Multiple Resources

### All Storage Accounts
```ruby
RSpec.describe 'All Production Storage Accounts' do
  let(:storage_accounts) do
    azure_resources(
      type: 'microsoft.storage/storageaccounts',
      tag: { key: 'environment', value: 'production' }
    )
  end

  it 'has production storage accounts' do
    expect(storage_accounts.count).to be > 0
  end

  it 'all have encryption enabled' do
    storage_accounts.all.each do |account|
      storage = azure_storage_account(name: account['name'])
      expect(storage).to have_encryption_enabled
    end
  end
end
```

## Custom Validation Logic

### Complex Business Rules
```ruby
describe azure_storage_account(name: 'mystorage') do
  it 'meets disaster recovery requirements' do
    if subject.tags['tier'] == 'critical'
      expect(subject.sku_tier).to eq('Premium')
      expect(subject.location).to be_in(['eastus', 'westus'])
    end
  end
end
```

## Negative Testing (Security)

### Ensure Insecure Configurations Don't Exist
```ruby
describe azure_sql_server(name: 'prod-sql') do
  it { should_not have_public_access }
end

describe azure_key_vault(name: 'prod-vault') do
  it { should have_purge_protection }  # Can't disable
end
```

## Testing Patterns by Resource Type

### Resource Groups
- ✓ Exists in correct region
- ✓ Has required tags
- ✓ Has expected resource count

### Storage Accounts
- ✓ Encryption enabled
- ✓ No public access (for sensitive data)
- ✓ Correct SKU tier
- ✓ In allowed regions

### Key Vaults
- ✓ Soft delete enabled
- ✓ Purge protection enabled
- ✓ RBAC authorization enabled
- ✓ No public access

### Virtual Networks
- ✓ Has required subnets
- ✓ CIDR blocks follow standards
- ✓ DNS servers configured

### App Services
- ✓ HTTPS only enforced
- ✓ Running state
- ✓ Correct runtime stack

## Running Specific Tests

```bash
# Run all tests
bundle exec rspec

# Run specific file
bundle exec rspec spec/storage_account_spec.rb

# Run specific test
bundle exec rspec spec/storage_account_spec.rb:10

# Run with documentation format
bundle exec rspec --format documentation

# Run tests matching pattern
bundle exec rspec --example "encryption"
```
