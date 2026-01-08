# graphSpec Cucumber Integration
# 
# This file integrates graphSpec with Cucumber, allowing you to write
# infrastructure tests using Gherkin syntax while leveraging the same
# Azure Resource Graph client and matchers used by RSpec tests.
#
# Usage:
#   Add this to your features/support/env.rb:
#   require_relative '../../graphSpec/lib/cucumber/graph_spec_cucumber'

require 'rspec'
require 'rspec/expectations'
require_relative '../azure_resource_graph_client'
require_relative '../azure_resource_helpers'
require_relative '../azure_matchers'

# Include graphSpec helpers in Cucumber World
World(AzureResourceHelpers)
