# graphSpec

A simple, BDD-style Ruby testing framework for Azure Resource Graph queries using RSpec.

## Features

- **InSpec-like syntax** for Azure infrastructure testing
- **No Azure SDK dependencies** - uses Azure CLI directly
- **Simple authentication** via `az login`
- **Custom matchers** for common assertions
- **Resource helpers** for Resource Groups, Storage Accounts, and more

## Prerequisites

- Azure CLI (`az`) installed and configured
- Ruby 2.6 or higher
- RSpec gem

## Installation

### Option 1: From RubyGems (Recommended)

```bash
# Install from RubyGems (once published)
gem install graph_spec

# Or add to your Gemfile
gem 'graph_spec'
```

### Option 2: From Source

```bash
# Clone and install locally
git clone https://github.com/yourusername/graphSpec.git
cd graphSpec
bundle install
gem build graph_spec.gemspec
gem install graph_spec-*.gem
```

### Option 3: Git Submodule

```bash
git submodule add https://github.com/yourusername/graphSpec.git lib/graphSpec
```

Then require in your spec_helper.rb:
```ruby
require_relative '../lib/graphSpec/lib/graph_spec'
```

### Option 4: Copy Source Files

Add graphSpec to your project by copying the `lib/` directory to your repository.

## Quick Start

### 1. Authenticate with Azure

```bash
az login
```

### 2. Create Your Project Structure

**For RSpec:**
```
your-project/
├── spec/
│   ├── spec_helper.rb      # Require 'graph_spec' here
│   └── infrastructure_spec.rb
```

**For Cucumber:**
```
your-project/
├── features/
│   ├── support/
│   │   └── env.rb          # Require 'graph_spec/cucumber' here
│   ├── step_definitions/
│   └── *.feature
```

### 3. Setup spec_helper.rb

**Basic Setup (Minimal):**
```ruby
require 'graph_spec'

RSpec.configure do |config|
  # Your custom config here
end
```

**Full Setup (With Options):**
```ruby
require 'dotenv/load'  # Optional: for environment variables
require 'graph_spec'

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.order = :random
  Kernel.srand config.seed
end
```

### 4. Write Your First Test

Create `spec/infrastructure_spec.rb`:
```ruby
require 'graph_spec'

describe azure_resource_group(name: 'production-rg') do
  it { should exist }
  it { should be_in_region('eastus') }
  it { should have_tag('environment', 'production') }
end

describe azure_storage_account(name: 'mystorageacct') do
  it { should exist }
  it { should have_https_only }
  it { should have_encryption_enabled }
  
  its(:sku_tier) { should eq('Standard') }
end
```

### 5. Run Your Tests

```bash
rspec spec/infrastructure_spec.rb
```

## API Reference

### Resource Helpers

#### `azure_resource_group(name:)`
Test Azure Resource Groups.

```ruby
describe azure_resource_group(name: 'production-rg') do
  it { should exist }
  it { should be_in_region('eastus') }
  it { should have_tag('environment', 'production') }
  it { should have_tag('cost-center') }
end
```

#### `azure_storage_account(name:)`
Test Azure Storage Accounts.

```ruby
describe azure_storage_account(name: 'mystorageacct') do
  it { should exist }
  it { should be_in_region('westus') }
  
  its(:sku_tier) { should eq('Standard') }
  its(:encryption_enabled?) { should be true }
end
```

#### `azure_virtual_network(name:)`
Test Azure Virtual Networks.

```ruby
describe azure_virtual_network(name: 'my-vnet') do
  it { should exist }
  it { should have_subnet('default') }
  
  its(:address_spaces) { should all(match(%r{/16$})) }
  its(:subnet_count) { should be >= 2 }
end
```

#### `azure_key_vault(name:)`
Test Azure Key Vaults.

```ruby
describe azure_key_vault(name: 'my-vault') do
  it { should exist }
  it { should have_soft_delete_enabled }
  it { should have_purge_protection }
  
  its(:sku_name) { should be_in(['standard', 'premium']) }
end
```

#### `azure_app_service(name:)`
Test Azure App Services.

```ruby
describe azure_app_service(name: 'my-web-app') do
  it { should exist }
  it { should be_running }
  it { should have_https_only }
  
  its(:state) { should eq('Running') }
end
```

#### `azure_sql_server(name:)`
Test Azure SQL Servers.

```ruby
describe azure_sql_server(name: 'my-sql-server') do
  it { should exist }
  it { should_not have_public_access }
  
  its(:version) { should be_in(['12.0']) }
end
```

#### `azure_virtual_machine(name:)`
Test Azure Virtual Machines.

```ruby
describe azure_virtual_machine(name: 'my-vm') do
  it { should exist }
  it { should be_running }
  
  its(:vm_size) { should match(/Standard_/) }
end
```

#### `azure_resource(type:, name:)`
Generic resource helper for any Azure resource type.

```ruby
describe azure_resource(type: 'microsoft.compute/disks', name: 'my-disk') do
  it { should exist }
  its(:location) { should eq('eastus') }
end
```

#### `azure_resources(type:, tag:)`
Query multiple resources by type and tag.

```ruby
let(:vms) do
  azure_resources(
    type: 'microsoft.compute/virtualmachines',
    tag: { key: 'environment', value: 'production' }
  )
end

it 'has production VMs' do
  expect(vms.count).to be > 0
end
```

### Custom Matchers

#### `exist`
Check if a resource exists in Azure.

```ruby
it { should exist }
it { should_not exist }
```

#### `be_in_region(region)`
Verify resource location.

```ruby
it { should be_in_region('eastus') }
```

#### `have_tag(key, value = nil)`
Check resource tags.

```ruby
it { should have_tag('environment', 'production') }  # Key and value
it { should have_tag('cost-center') }                # Just key exists
```

#### `be_in(list)` (InSpec-inspired)
Check if a value is in a list of allowed values.

```ruby
its(:location) { should be_in(['eastus', 'westus', 'centralus']) }
its(:sku_tier) { should be_in(['Standard', 'Premium']) }
```

#### `be_enabled` (InSpec-inspired)
Check if a feature or service is enabled.

```ruby
it { should be_enabled }  # For resources with enabled? method
```

#### `be_running` (InSpec-inspired)
Check if a service is running.

```ruby
it { should be_running }  # For App Services, VMs, etc.
```

#### `have_encryption_enabled`
Check if encryption is enabled on a resource.

```ruby
describe azure_storage_account(name: 'mystorage') do
  it { should have_encryption_enabled }
end
```

#### `have_https_only`
Check if HTTPS-only is enforced.

```ruby
describe azure_app_service(name: 'myapp') do
  it { should have_https_only }
end
```

#### `have_public_access`
Check if public network access is enabled.

```ruby
describe azure_sql_server(name: 'myserver') do
  it { should_not have_public_access }  # Security best practice
end
```

#### `have_soft_delete_enabled`
Check if soft delete is enabled (Key Vaults, etc.).

```ruby
describe azure_key_vault(name: 'myvault') do
  it { should have_soft_delete_enabled }
end
```

#### `have_purge_protection`
Check if purge protection is enabled.

```ruby
describe azure_key_vault(name: 'myvault') do
  it { should have_purge_protection }
end
```

#### `have_rbac_authorization`
Check if RBAC authorization is enabled.

```ruby
describe azure_key_vault(name: 'myvault') do
  it { should have_rbac_authorization }
end
```

#### `have_subnet(name)`
Check if a virtual network has a specific subnet.

```ruby
describe azure_virtual_network(name: 'myvnet') do
  it { should have_subnet('default') }
  it { should have_subnet('backend') }
end
```

#### `be_sku(tier)`
Check resource SKU tier.

```ruby
describe azure_storage_account(name: 'mystorage') do
  it { should be_sku('Standard') }
  it { should_not be_sku('Premium') }
end
```

### Combining Matchers

You can combine multiple matchers for comprehensive tests:

```ruby
describe azure_storage_account(name: 'productionstorageacct') do
  # Basic checks
  it { should exist }
  it { should be_in_region('eastus') }
  it { should have_tag('environment', 'production') }
  
  # Security checks
  it { should have_encryption_enabled }
  it { should be_sku('Standard') }
  
  # Properties
  its(:resource_group) { should eq('production-rg') }
  its(:location) { should be_in(['eastus', 'eastus2']) }
end
```

```ruby
it { should have_tag('environment', 'production') }  # Key and value
it { should have_tag('cost-center') }                # Just key exists
```

### Direct Client Usage

For custom queries, use `AzureResourceGraphClient` directly:

```ruby
let(:client) { AzureResourceGraphClient.new }

it 'finds all App Services' do
  results = client.query(<<~KQL)
    Resources
    | where type == 'microsoft.web/sites'
    | project name, location
  KQL
  
  expect(results).to be_an(Array)
end
```

## How It Works

graphSpec shells out to Azure CLI commands (`az graph query`) and parses the JSON results. This means:

- Uses your existing `az login` session for authentication
- No complex Azure SDK dependencies
- Easy to debug - you can run the same KQL queries in Azure Portal
- Works anywhere Azure CLI works (local, CI/CD, containers)

## Development & Build Commands

All commands are available via the Makefile:

```bash
make help                  # Show all available commands

# Development
make install              # Install dependencies (bundle install)
make test                 # Run tests locally

# Building
make build                # Build gem package
make install-gem          # Build and install gem locally
make clean                # Clean build artifacts

# Publishing
make publish              # Publish gem to RubyGems
make tag                  # Create git version tag

# Quick test locally
make install-gem && rspec spec/
```

## Publishing to RubyGems

### Prerequisites

1. **Update metadata** in these files:
   - `graph_spec.gemspec` - Add your name, email, GitHub URL
   - `lib/graph_spec/version.rb` - Update version number
   - `CHANGELOG.md` - Document your changes
   - `LICENSE` - Add your name

2. **Create RubyGems account** at https://rubygems.org

### Publishing Steps

```bash
# One-time setup
gem signin

# Build and test locally
make build
make install-gem
make test

# Create version tag
make tag

# Publish to RubyGems
make publish

# Or manually:
gem build graph_spec.gemspec
gem push graph_spec-0.1.0.gem
```

### Version Bump Workflow

1. Update `lib/graph_spec/version.rb`
2. Update `CHANGELOG.md` with changes
3. Run `make build` to build the new version
4. Run `make tag` to create a git tag
5. Run `make publish` to publish to RubyGems
6. Push tags: `git push --tags`

## CI/CD Integration

### GitHub Actions Example

```yaml
# .github/workflows/ci.yml
name: CI
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: azure/login@v1
        with:
          creds: ${{ secrets.AZURE_CREDENTIALS }}
      - uses: ruby/setup-ruby@v1
        with:
          ruby-version: 3.0
          bundler-cache: true
      - run: rspec
```

### Service Principal Authentication

For CI/CD pipelines, use a Service Principal instead of interactive login:

```bash
az login --service-principal \
  -u $AZURE_CLIENT_ID \
  -p $AZURE_CLIENT_SECRET \
  --tenant $AZURE_TENANT_ID
```

## Pro Tips

- 💡 **Test locally first**: Use `az login` and test your specs before committing
- 🔒 **Security**: Use Service Principal authentication in CI/CD pipelines
- 📦 **Distribution**: Publish to RubyGems for easy team adoption
- 🔍 **Debugging**: Run KQL queries directly in Azure Portal to verify syntax
- ⚡ **Performance**: Use `azure_resources()` for bulk queries instead of multiple individual resource calls
- 📝 **Documentation**: Keep CHANGELOG.md updated for version tracking

## Documentation & Resources

- [docs/CUCUMBER.md](docs/CUCUMBER.md) - Cucumber/BDD integration guide
- [docs/MATCHERS.md](docs/MATCHERS.md) - Complete matchers reference
- [docs/PATTERNS.md](docs/PATTERNS.md) - Testing patterns and best practices
- [docs/EXAMPLE_COMPLIANCE.md](docs/EXAMPLE_COMPLIANCE.md) - Compliance testing examples
- [docs/INSPEC_MATCHERS.md](docs/INSPEC_MATCHERS.md) - InSpec-style matchers
- [examples/](examples/) - Example test files
- [Makefile](Makefile) - Available build commands

## Troubleshooting

### Common Issues

**Problem: `az: command not found`**
```bash
# Install Azure CLI
# macOS:
brew install azure-cli
# Linux/WSL:
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
```

**Problem: "Please run 'az login'"**
```bash
az login
# Or for CI/CD:
az login --service-principal -u $CLIENT_ID -p $SECRET --tenant $TENANT_ID
```

**Problem: Query returns no results**
- Verify resource exists in Azure Portal
- Check resource name spelling (case-sensitive)
- Ensure you're logged into the correct subscription: `az account show`

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development Setup

```bash
git clone https://github.com/yourusername/graphSpec.git
cd graphSpec
bundle install
make test
```

## License

MIT
