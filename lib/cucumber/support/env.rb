# Cucumber Environment Configuration for graphSpec
#
# This file is loaded before any feature files are run and sets up
# the graphSpec integration with Cucumber.

# Load the graphSpec Cucumber integration
require_relative '../../cucumber/graph_spec_cucumber'

# Optionally load environment variables from .env file
# Uncomment if you want to use dotenv:
# require 'dotenv/load'

# Configure Cucumber-specific settings
Around do |scenario, block|
  # Optional: Add timing or other around hooks
  block.call
end

Before do
  # Optional: Setup before each scenario
  # For example, clear any cached data if needed
end

After do |scenario|
  # Optional: Cleanup after each scenario
  if scenario.failed?
    # You can add custom failure handling here
    # For example, capture additional debugging info
  end
end

# Improve error message formatting for Azure errors
Around do |scenario, block|
  begin
    block.call
  rescue AzureQueryError => e
    # Re-raise with cleaner message
    raise e
  end
end
