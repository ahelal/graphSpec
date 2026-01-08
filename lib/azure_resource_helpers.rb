module AzureResourceHelpers
  # Class variable to hold the shared cache across all instances
  @@resource_cache = {}
  
  # Generic resource helper - works for any Azure resource type
  def azure_resource(type:, name:)
    AzureResource.new(type, name, azure_client, resource_cache)
  end

  # Specific resource helpers with resource-specific methods
  def azure_resource_group(name:)
    AzureResourceGroup.new(name, azure_client, resource_cache)
  end

  def azure_storage_account(name:)
    AzureStorageAccount.new(name, azure_client, resource_cache)
  end

  def azure_virtual_network(name:)
    AzureVirtualNetwork.new(name, azure_client, resource_cache)
  end

  def azure_key_vault(name:)
    AzureKeyVault.new(name, azure_client, resource_cache)
  end

  def azure_virtual_machine(name:)
    AzureVirtualMachine.new(name, azure_client, resource_cache)
  end

  def azure_app_service(name:)
    AzureAppService.new(name, azure_client, resource_cache)
  end

  def azure_sql_server(name:)
    AzureSqlServer.new(name, azure_client, resource_cache)
  end

  # Query multiple resources
  def azure_resources(type:, tag: nil)
    AzureResources.new(type, azure_client, resource_cache, tag: tag)
  end

  private

  def azure_client
    @azure_client ||= AzureResourceGraphClient.new
  end

  # Shared cache for resource data across all specs
  # This persists across all RSpec examples in the test run
  def resource_cache
    @@resource_cache
  end
end

# Base class for all Azure resources with common properties
class AzureResourceBase
  attr_reader :name

  def initialize(name, client, cache, resource_type)
    @name = name
    @client = client
    @cache = cache
    @resource_type = resource_type
  end

  # Common properties available on all Azure resources
  def exist?
    resource.present?
  end

  def id
    resource&.dig('id')
  end

  def location
    resource&.dig('location')
  end

  def tags
    resource&.dig('tags') || {}
  end

  def type
    resource&.dig('type')
  end

  def resource_group
    id&.split('/')&.[](4) # Extract RG from resource ID
  end

  def to_s
    "#{self.class.name.gsub('Azure', 'Azure ')} '#{name}'"
  end

  protected

  def resource
    cache_key = "#{@resource_type}:#{name}"
    @cache[cache_key] ||= fetch_resource
  end

  def fetch_resource
    query = <<~KQL
      Resources
      | where type == '#{@resource_type}'
      | where name == '#{name}'
    KQL
    @client.query(query).first
  end
end

# Generic resource helper class
class AzureResource < AzureResourceBase
  attr_reader :type

  def initialize(type, name, client, cache)
    @type = type
    super(name, client, cache, type)
  end

  def properties
    resource&.dig('properties') || {}
  end
end

class AzureResourceGroup < AzureResourceBase
  def initialize(name, client, cache)
    super(name, client, cache, 'microsoft.resources/subscriptions/resourcegroups')
  end

  def resource_count
    cache_key = "#{@resource_type}:#{name}:count"
    @cache[cache_key] ||= begin
      query = <<~KQL
        Resources
        | where resourceGroup =~ '#{name}'
        | count
      KQL
      @client.query(query).first['Count']
    end
  end

  protected

  def fetch_resource
    # Resource groups use ResourceContainers table
    query = <<~KQL
      ResourceContainers
      | where type == 'microsoft.resources/subscriptions/resourcegroups'
      | where name == '#{name}'
    KQL
    @client.query(query).first
  end
end

class AzureStorageAccount < AzureResourceBase
  def initialize(name, client, cache)
    super(name, client, cache, 'microsoft.storage/storageaccounts')
  end

  def sku_tier
    resource&.dig('sku', 'tier')
  end

  def encryption_enabled?
    resource&.dig('properties', 'encryption', 'services', 'blob', 'enabled') == true
  end
end

class AzureVirtualNetwork < AzureResourceBase
  def initialize(name, client, cache)
    super(name, client, cache, 'microsoft.network/virtualnetworks')
  end

  def address_spaces
    resource&.dig('properties', 'addressSpace', 'addressPrefixes') || []
  end

  def subnets
    resource&.dig('properties', 'subnets') || []
  end

  def subnet_count
    subnets.length
  end

  def dns_servers
    resource&.dig('properties', 'dhcpOptions', 'dnsServers') || []
  end
end

class AzureKeyVault < AzureResourceBase
  def initialize(name, client, cache)
    super(name, client, cache, 'microsoft.keyvault/vaults')
  end

  def sku_name
    resource&.dig('properties', 'sku', 'name')
  end

  def soft_delete_enabled?
    resource&.dig('properties', 'enableSoftDelete') == true
  end

  def purge_protection_enabled?
    resource&.dig('properties', 'enablePurgeProtection') == true
  end

  def rbac_authorization_enabled?
    resource&.dig('properties', 'enableRbacAuthorization') == true
  end
end

class AzureVirtualMachine < AzureResourceBase
  def initialize(name, client, cache)
    super(name, client, cache, 'microsoft.compute/virtualmachines')
  end

  def vm_size
    resource&.dig('properties', 'hardwareProfile', 'vmSize')
  end

  def os_type
    resource&.dig('properties', 'storageProfile', 'osDisk', 'osType')
  end

  def image_reference
    resource&.dig('properties', 'storageProfile', 'imageReference')
  end
end

class AzureAppService < AzureResourceBase
  def initialize(name, client, cache)
    super(name, client, cache, 'microsoft.web/sites')
  end

  def kind
    resource&.dig('kind')
  end

  def https_only?
    resource&.dig('properties', 'httpsOnly') == true
  end

  def state
    resource&.dig('properties', 'state')
  end

  def runtime_stack
    resource&.dig('properties', 'siteConfig', 'linuxFxVersion') || 
    resource&.dig('properties', 'siteConfig', 'windowsFxVersion')
  end
end

class AzureSqlServer < AzureResourceBase
  def initialize(name, client, cache)
    super(name, client, cache, 'microsoft.sql/servers')
  end

  def version
    resource&.dig('properties', 'version')
  end

  def admin_login
    resource&.dig('properties', 'administratorLogin')
  end

  def public_network_access
    resource&.dig('properties', 'publicNetworkAccess')
  end
end

class AzureResources
  def initialize(type, client, cache, tag: nil)
    @type = type
    @client = client
    @cache = cache
    @tag = tag
  end

  def all
    cache_key = "resources:#{@type}:#{@tag}"
    @cache[cache_key] ||= fetch_resources
  end

  def count
    all.count
  end

  def exist?
    count > 0
  end

  private

  def fetch_resources
    if @tag
      @client.find_resources_by_tag(@tag[:key], @tag[:value]).select do |r|
        r['type'] == @type.downcase
      end
    else
      @client.find_resources_by_type(@type)
    end
  end
end

# Monkey patch for simple presence check
class Object
  def present?
    !nil? && (!respond_to?(:empty?) || !empty?)
  end
end
