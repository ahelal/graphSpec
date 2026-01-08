require 'json'
require 'open3'

# Custom error class for cleaner error messages
class AzureQueryError < StandardError; end

class AzureResourceGraphClient
  def initialize
    @subscription_id = ENV['AZURE_SUBSCRIPTION_ID']
    verify_az_cli
  end

  # Execute a Resource Graph query
  def query(kql_query, subscriptions: [@subscription_id])
    # Build the az graph query command
    subscription_args = subscriptions.map { |s| "--subscriptions '#{s}'" }.join(' ')
    command = "az graph query --graph-query \"#{escape_query(kql_query)}\" #{subscription_args} --output json"
    
    stdout, stderr, status = Open3.capture3(command)
    
    unless status.success?
      # Clean error message for better readability
      error_msg = if stderr.include?('SubscriptionsContainInvalidGuids')
        "Azure subscription not configured. Please run 'az login' and set AZURE_SUBSCRIPTION_ID."
      elsif stderr.include?('az: command not found') || stderr.include?('not recognized')
        "Azure CLI not found. Please install Azure CLI: https://docs.microsoft.com/cli/azure/install-azure-cli"
      elsif stderr.include?('please run \'az login\'')
        "Not logged into Azure. Please run 'az login'."
      else
        "Azure Resource Graph query failed: #{stderr.lines.first(3).join.strip}"
      end
      raise AzureQueryError, error_msg
    end

    begin
      result = JSON.parse(stdout)
      # Azure CLI returns results in a 'data' field
      result['data'] || []
    rescue JSON::ParserError => e
      raise "Failed to parse Azure Resource Graph response: #{e.message}"
    end
  end

  # Find resource group by name
  def find_resource_group(name)
    query = <<~KQL
      ResourceContainers
      | where type == 'microsoft.resources/subscriptions/resourcegroups'
      | where name == '#{name}'
    KQL
    
    results = query(query)
    results.first
  end

  # Find resources by type
  def find_resources_by_type(type)
    query = <<~KQL
      Resources
      | where type == '#{type.downcase}'
    KQL
    
    query(query)
  end

  # Find resources by tag
  def find_resources_by_tag(tag_key, tag_value)
    query = <<~KQL
      Resources
      | where tags['#{tag_key}'] == '#{tag_value}'
    KQL
    
    query(query)
  end

  private

  def verify_az_cli
    # Check if az CLI is installed and user is logged in
    stdout, stderr, status = Open3.capture3('az account show --output json')
    
    unless status.success?
      raise "Azure CLI not available or not logged in. Please run 'az login' first. Error: #{stderr}"
    end
  end

  def escape_query(query)
    # Escape double quotes and backslashes for shell
    query.gsub('\\', '\\\\\\').gsub('"', '\\"').gsub("\n", ' ').strip
  end
end
