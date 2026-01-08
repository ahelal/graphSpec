# GraphSpec Matchers Reference

This document describes all available matchers in graphSpec, including InSpec-inspired matchers for better Azure infrastructure testing.

## Universal Matchers

These matchers work with any Azure resource that has the corresponding property or method.

### `exist`

Tests if a resource exists in Azure.

**Usage:**
```ruby
describe azure_resource_group(name: 'my-rg') do
  it { should exist }
end

describe azure_storage_account(name: 'nonexistent') do
  it { should_not exist }
end
```

**When it passes:**
- The resource is found in Azure Resource Graph

### `be_in_region(region)`

Tests if a resource is located in a specific Azure region.

**Usage:**
```ruby
describe azure_virtual_network(name: 'my-vnet') do
  it { should be_in_region('eastus') }
end
```

**Failure message example:**
```
expected Azure Virtual Network 'my-vnet' to be in region 'westus', but it's in 'eastus'
```

### `have_tag(key, value = nil)`

Tests if a resource has a specific tag. Can check for tag existence (key only) or exact tag value (key and value).

**Usage:**
```ruby
describe azure_resource_group(name: 'production-rg') do
  # Check if tag exists
  it { should have_tag('environment') }
  
  # Check tag key and value
  it { should have_tag('environment', 'production') }
  it { should have_tag('cost-center', 'engineering') }
end
```

**Failure message examples:**
```
expected Azure Resource Group 'my-rg' to have tag 'owner', available tags: ["environment", "cost-center"]
expected Azure Resource Group 'my-rg' to have tag 'environment' with value 'staging', but got 'production'
```

## InSpec-Inspired Matchers

These matchers follow InSpec naming conventions for familiarity with infrastructure testing patterns.

### `be_in(list)`

Tests if a value is in a list of allowed values. Works with both single values and arrays.

**Usage:**
```ruby
describe azure_storage_account(name: 'mystorage') do
  # Check property against allowed values
  its(:location) { should be_in(['eastus', 'westus', 'centralus']) }
  its(:sku_tier) { should be_in(['Standard', 'Premium']) }
end

# Can also test arrays
describe azure_virtual_network(name: 'my-vnet') do
  its(:address_spaces) { should be_in(['10.0.0.0/16', '10.1.0.0/16']) }
end
```

**When it passes:**
- For single values: the value is in the provided list
- For arrays: ALL items in the array are in the provided list

**Typical use cases:**
- Validating regions are in allowed list
- Checking SKU tiers match approved tiers
- Ensuring resources use allowed naming patterns

### `be_enabled`

Tests if a feature or service is enabled on a resource.

**Usage:**
```ruby
describe azure_key_vault(name: 'my-vault') do
  it { should be_enabled }  # If the resource has an enabled? method
end
```

**When it passes:**
- Resource responds to `enabled?` and returns `true`

### `be_running`

Tests if a service or application is in a running state.

**Usage:**
```ruby
describe azure_app_service(name: 'my-web-app') do
  it { should be_running }
end

describe azure_virtual_machine(name: 'my-vm') do
  it { should be_running }
end
```

**When it passes:**
- Resource has `running?` method that returns `true`, OR
- Resource has `state` property that equals 'running' (case-insensitive)

**Failure message example:**
```
expected Azure App Service 'my-web-app' to be running, but state is 'stopped'
```

### `be_sku(tier)`

Tests if a resource has a specific SKU tier.

**Usage:**
```ruby
describe azure_storage_account(name: 'mystorage') do
  it { should be_sku('Standard') }
  it { should_not be_sku('Premium') }
end

describe azure_key_vault(name: 'my-vault') do
  it { should be_sku('standard') }
end
```

**When it passes:**
- Resource's `sku_tier` or `sku_name` matches the expected value

**Typical use cases:**
- Ensuring cost controls (no Premium tier in dev)
- Validating performance requirements (Premium for production)

## Security & Compliance Matchers

These matchers help test common Azure security best practices.

### `have_encryption_enabled`

Tests if encryption is enabled on a resource (typically Storage Accounts).

**Usage:**
```ruby
describe azure_storage_account(name: 'securestorageacct') do
  it { should have_encryption_enabled }
end
```

**When it passes:**
- Resource has `encryption_enabled?` method that returns `true`

**Best practices:**
- All production storage accounts should have encryption enabled
- Use in compliance tests

### `have_https_only`

Tests if HTTPS-only is enforced (typically App Services).

**Usage:**
```ruby
describe azure_app_service(name: 'my-api') do
  it { should have_https_only }
end
```

**When it passes:**
- Resource has `https_only?` method that returns `true`

**Best practices:**
- All web apps should enforce HTTPS in production
- Part of security baseline tests

### `have_public_access`

Tests if public network access is enabled.

**Usage:**
```ruby
describe azure_sql_server(name: 'prod-sql-server') do
  # Security best practice: disable public access
  it { should_not have_public_access }
end

describe azure_storage_account(name: 'public-assets') do
  # Some resources legitimately need public access
  it { should have_public_access }
end
```

**When it passes:**
- Resource's `public_network_access` property is 'enabled' or `true`

**Failure message example:**
```
expected Azure Sql Server 'prod-sql-server' not to have public access
```

### `have_soft_delete_enabled`

Tests if soft delete is enabled (Key Vaults, etc.).

**Usage:**
```ruby
describe azure_key_vault(name: 'production-vault') do
  it { should have_soft_delete_enabled }
end
```

**When it passes:**
- Resource has `soft_delete_enabled?` method that returns `true`

**Best practices:**
- Enable on all production Key Vaults
- Protects against accidental deletion

### `have_purge_protection`

Tests if purge protection is enabled (prevents permanent deletion).

**Usage:**
```ruby
describe azure_key_vault(name: 'production-vault') do
  it { should have_purge_protection }
end
```

**When it passes:**
- Resource has `purge_protection_enabled?` method that returns `true`

**Best practices:**
- Required for compliance (SOC2, PCI-DSS)
- Prevents malicious or accidental permanent deletion

### `have_rbac_authorization`

Tests if RBAC (Role-Based Access Control) authorization is enabled.

**Usage:**
```ruby
describe azure_key_vault(name: 'my-vault') do
  it { should have_rbac_authorization }
end
```

**When it passes:**
- Resource has `rbac_authorization_enabled?` method that returns `true`

**Best practices:**
- Modern approach to Key Vault access management
- Better integration with Azure AD

## Network Matchers

### `have_subnet(name)`

Tests if a virtual network has a specific subnet.

**Usage:**
```ruby
describe azure_virtual_network(name: 'hub-vnet') do
  it { should have_subnet('default') }
  it { should have_subnet('gateway-subnet') }
  it { should have_subnet('AzureFirewallSubnet') }
  it { should_not have_subnet('deprecated-subnet') }
end
```

**When it passes:**
- Virtual network has a subnet with the specified name

**Failure message example:**
```
expected Azure Virtual Network 'hub-vnet' to have subnet 'backend', available subnets: default, frontend
```

## Combining Matchers

You can combine multiple matchers for comprehensive resource testing:

### Example: Storage Account Security Baseline

```ruby
describe azure_storage_account(name: 'production-storage') do
  # Existence and location
  it { should exist }
  it { should be_in_region('eastus') }
  
  # Tagging
  it { should have_tag('environment', 'production') }
  it { should have_tag('data-classification', 'confidential') }
  
  # Security
  it { should have_encryption_enabled }
  it { should_not have_public_access }
  
  # Configuration
  it { should be_sku('Standard') }
  
  # Resource group
  its(:resource_group) { should eq('production-rg') }
  
  # Allowed regions
  its(:location) { should be_in(['eastus', 'eastus2', 'centralus']) }
end
```

### Example: Key Vault Compliance Check

```ruby
describe azure_key_vault(name: 'prod-kv-secrets') do
  it { should exist }
  it { should be_in_region('eastus') }
  
  # Compliance requirements
  it { should have_soft_delete_enabled }
  it { should have_purge_protection }
  it { should have_rbac_authorization }
  it { should_not have_public_access }
  
  # Tagging
  it { should have_tag('compliance', 'pci-dss') }
  it { should have_tag('environment', 'production') }
  
  # SKU
  it { should be_sku('standard') }
end
```

### Example: Virtual Network Configuration

```ruby
describe azure_virtual_network(name: 'hub-vnet') do
  it { should exist }
  it { should be_in_region('eastus') }
  
  # Subnet requirements
  it { should have_subnet('GatewaySubnet') }
  it { should have_subnet('AzureFirewallSubnet') }
  it { should have_subnet('default') }
  
  # Address space validation
  its(:address_spaces) { should all(match(%r{^10\.0\.\d+\.0/\d+$})) }
  its(:subnet_count) { should be >= 3 }
  
  # DNS configuration
  its(:dns_servers) { should_not be_empty }
end
```

## RSpec Standard Matchers

graphSpec also supports all standard RSpec matchers when used with `its()`:

```ruby
describe azure_storage_account(name: 'mystorage') do
  # Equality
  its(:sku_tier) { should eq('Standard') }
  
  # Comparison
  its(:creation_time) { should be > Time.now - 86400 }
  
  # Pattern matching
  its(:name) { should match(/^[a-z0-9]{3,24}$/) }
  
  # Collection matchers
  its(:tags) { should include('environment') }
  
  # All matcher
  its(:address_spaces) { should all(match(%r{/\d{1,2}$})) }
end
```

## Tips and Best Practices

1. **Use semantic matchers**: Prefer `have_encryption_enabled` over checking `its(:encryption_enabled?) { should be true }`
   
2. **Combine for comprehensiveness**: Group related checks together for better test organization

3. **Be specific with failures**: The custom matchers provide descriptive failure messages

4. **Layer your tests**: 
   - Basic: existence, location, tags
   - Security: encryption, access controls, purge protection
   - Configuration: SKU, properties, relationships

5. **Use `be_in` for allowed values**: Better than multiple `eq` checks

6. **Negative tests matter**: Test both `should` and `should_not` for security controls

## Extending Matchers

You can add custom matchers by defining them in your spec files or a shared helper:

```ruby
RSpec::Matchers.define :have_disaster_recovery_enabled do
  match do |resource|
    # Your custom logic
    resource.respond_to?(:geo_redundant?) && resource.geo_redundant?
  end
  
  failure_message do |resource|
    "expected #{resource} to have disaster recovery enabled"
  end
end
```
