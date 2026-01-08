# Example spec_helper.rb for graphSpec
#
# Copy this file to your project's spec/spec_helper.rb

# For Ruby Gem installation:
require 'graph_spec'

# For local/source installation:
# require_relative '../path/to/graphSpec/lib/graph_spec'

# Optional: Add custom RSpec configuration
RSpec.configure do |config|
  # Add any custom configuration here
  # graphSpec already configures sensible defaults
  
  # Example: Add custom metadata
  # config.before(:suite) do
  #   puts "Running graphSpec tests against Azure subscription: #{ENV['AZURE_SUBSCRIPTION_ID']}"
  # end
end
