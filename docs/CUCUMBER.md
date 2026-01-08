# graphSpec Cucumber Integration

Cucumber/Gherkin support for graphSpec, enabling BDD-style infrastructure testing with business-readable scenarios.

## Quick Start

### 1. Install Dependencies

Add Cucumber to your Gemfile:

```ruby
# Gemfile
source 'https://rubygems.org'

gem 'rspec'
gem 'rspec-its'
gem 'cucumber'  # Add this for Gherkin support
```

Then install:

```bash
cd tdd/infra/tests
bundle install
```

### 2. Project Structure

Your test directory should look like this:

```
tdd/infra/tests/
├── Gemfile
├── cucumber.yml                    # Cucumber configuration
├── features/                       # Gherkin feature files
│   ├── support/
│   │   └── env.rb                 # Load graphSpec
│   ├── storage_account.feature
│   └── virtual_networks.feature
├── spec/                          # RSpec tests (existing)
│   ├── spec_helper.rb
│   └── storage_account_spec.rb
└── reports/                       # Generated reports (optional)
```

### 3. Write Your First Feature

Create a feature file in `features/`:

```gherkin
# features/storage_account.feature
Feature: Azure Storage Account Compliance
  As a DevOps engineer
  I want to ensure storage accounts meet security standards
  So that our data is protected

  Scenario: Production storage account validation
    Given an Azure storage account named "myaccount"
    Then the storage account should exist
    And it should be in region "westus"
    And encryption should be enabled
    And it should have tag "environment" with value "production"
```

### 4. Run Your Tests

```bash
# Run all features
cucumber

# Run specific profile
cucumber -p smoke
cucumber -p security

# Run specific feature
cucumber features/storage_account.feature

# Run specific tag
cucumber --tags @security
```

## Available Step Definitions

### Resource Group Steps

```gherkin
Given an Azure resource group named "my-rg"
Given a resource group named "my-rg"

Then the resource group should exist
Then it should be in region "eastus"
Then it should have tag "environment"
Then it should have tag "environment" with value "production"
```

### Storage Account Steps

```gherkin
Given an Azure storage account named "mystorageaccount"
Given a storage account named "mystorageaccount"

Then the storage account should exist
Then it should use "Standard" tier SKU
Then it should be SKU "Standard"
Then encryption should be enabled
Then it should have encryption enabled
Then the SKU tier should be "Standard"
Then its SKU tier should be in "Standard, Premium"
```

### Virtual Network Steps

```gherkin
Given an Azure virtual network named "my-vnet"
Given a virtual network named "my-vnet"

Then the virtual network should exist
Then it should have address space "10.0.0.0/16"
Then it should have 3 subnets
Then it should have subnet "default"
Then DDoS protection should be enabled
```

### Common Steps (work with any resource)

```gherkin
Then it should exist
Then it should not exist
Then it should be in region "westus"
Then it should have tag "team" with value "infrastructure"
Then its location should be "westus"
Then its resource group should be "my-rg"
```

## Example Feature Files

### Storage Account with Background

```gherkin
@storage @compliance
Feature: Storage Account Security

  Background:
    Given an Azure storage account named "prodstg001"

  @smoke
  Scenario: Basic validation
    Then the storage account should exist
    And it should be in region "eastus"

  @security
  Scenario: Security requirements
    Then encryption should be enabled
    And it should use "Standard" tier SKU
```

### Scenario Outline for Multiple Resources

```gherkin
Feature: Multi-region storage compliance

  Scenario Outline: Validate storage accounts across regions
    Given an Azure storage account named "<account_name>"
    Then the storage account should exist
    And it should be in region "<region>"
    And encryption should be enabled

    Examples:
      | account_name | region  |
      | stgeast001   | eastus  |
      | stgwest001   | westus  |
      | stgcentral   | centralus |
```

## Cucumber Profiles

Predefined profiles in [cucumber.yml](../../../tdd/infra/tests/cucumber.yml):

| Profile | Description | Command |
|---------|-------------|---------|
| `default` | Run all features | `cucumber` |
| `smoke` | Quick smoke tests | `cucumber -p smoke` |
| `security` | Security compliance | `cucumber -p security` |
| `compliance` | All compliance tests | `cucumber -p compliance` |
| `html` | Generate HTML report | `cucumber -p html` |
| `ci` | CI/CD mode with JSON | `cucumber -p ci` |
| `dry_run` | Check steps without running | `cucumber -p dry_run` |

## Tags

Organize and filter tests using tags:

```gherkin
@storage @security @critical
Scenario: Critical security validation
  # ...
```

Run specific tags:

```bash
# Run all security tests
cucumber --tags @security

# Run security OR compliance
cucumber --tags "@security or @compliance"

# Run security AND critical (not just security)
cucumber --tags "@security and @critical"

# Exclude WIP tests
cucumber --tags "not @wip"
```

## RSpec vs Cucumber: When to Use Each

### Use RSpec When:
- ✅ Writing detailed technical tests
- ✅ Testing edge cases and error handling
- ✅ Developers are the primary audience
- ✅ You need the full power of Ruby
- ✅ Complex assertions and custom matchers

### Use Cucumber When:
- ✅ Tests should be readable by non-technical stakeholders
- ✅ Documenting compliance requirements
- ✅ Creating living documentation
- ✅ Business requirements drive testing
- ✅ Acceptance criteria validation

### Hybrid Approach (Recommended):
Use both! RSpec for technical unit tests, Cucumber for high-level compliance scenarios. They share the same graphSpec infrastructure.

## Advanced Usage

### Custom Step Definitions

Add your own steps in `features/step_definitions/`:

```ruby
# features/step_definitions/custom_steps.rb
Given('a production environment') do
  @environment = 'production'
end

Then('all resources should have production tags') do
  expect(@current_resource).to have_tag('environment', 'production')
  expect(@current_resource).to have_tag('cost-center')
end
```

### Hooks for Setup/Teardown

Add hooks in `features/support/env.rb`:

```ruby
Before do
  # Setup before each scenario
  puts "Starting scenario..."
end

After do |scenario|
  if scenario.failed?
    puts "Scenario failed: #{scenario.name}"
  end
end

Before('@security') do
  # Runs only before security-tagged scenarios
  puts "Running security test..."
end
```

### Generate HTML Reports

```bash
cucumber -p html
open reports/cucumber.html
```

## Integration with Existing RSpec Tests

Your existing RSpec tests continue to work unchanged:

```bash
# Run RSpec tests
rspec

# Run Cucumber tests
cucumber

# Run both in CI/CD
rspec && cucumber
```

Both testing frameworks use the same graphSpec core, ensuring consistency.

## Troubleshooting

### "Undefined step" errors

Run a dry run to see which steps are undefined:

```bash
cucumber -p dry_run
```

### Need to add a new resource type?

1. Add helper in [azure_resource_helpers.rb](../lib/azure_resource_helpers.rb)
2. Create step definitions in `graphSpec/lib/cucumber/step_definitions/`
3. Write your feature file

### Step definitions not found

Ensure your `cucumber.yml` includes the correct paths:

```yaml
default: --require graphSpec/lib/cucumber/step_definitions
```

## Next Steps

1. ✅ **Installation complete** - Run `bundle install` 
2. ✅ **Example feature created** - See [storage_account.feature](../../../tdd/infra/tests/features/storage_account.feature)
3. 📝 **Write your features** - Add more `.feature` files
4. 🏃 **Run tests** - Execute `cucumber` from your tests directory

## Resources

- [Cucumber Documentation](https://cucumber.io/docs/cucumber/)
- [Gherkin Syntax](https://cucumber.io/docs/gherkin/reference/)
- [graphSpec RSpec Docs](../docs/README.md)
