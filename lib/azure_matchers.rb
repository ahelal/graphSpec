RSpec::Matchers.define :exist do
  match do |resource|
    resource.exist?
  end

  failure_message do |resource|
    "expected #{resource} to exist in Azure"
  end

  failure_message_when_negated do |resource|
    "expected #{resource} not to exist in Azure"
  end
end

RSpec::Matchers.define :have_tag do |key, value = nil|
  match do |resource|
    if value
      resource.tags[key] == value
    else
      resource.tags.key?(key)
    end
  end

  failure_message do |resource|
    if value
      "expected #{resource} to have tag '#{key}' with value '#{value}', but got '#{resource.tags[key]}'"
    else
      "expected #{resource} to have tag '#{key}', available tags: #{resource.tags.keys}"
    end
  end
end

RSpec::Matchers.define :be_in_region do |region|
  match do |resource|
    resource.location == region
  end

  failure_message do |resource|
    "expected #{resource} to be in region '#{region}', but it's in '#{resource.location}'"
  end
end

# InSpec-inspired matchers

RSpec::Matchers.define :be_enabled do
  match do |resource|
    if resource.respond_to?(:enabled?)
      resource.enabled? == true
    else
      false
    end
  end

  failure_message do |resource|
    "expected #{resource} to be enabled"
  end

  failure_message_when_negated do |resource|
    "expected #{resource} not to be enabled"
  end
end

RSpec::Matchers.define :be_running do
  match do |resource|
    if resource.respond_to?(:running?)
      resource.running? == true
    elsif resource.respond_to?(:state)
      resource.state&.downcase == 'running'
    else
      false
    end
  end

  failure_message do |resource|
    state = resource.respond_to?(:state) ? resource.state : 'unknown'
    "expected #{resource} to be running, but state is '#{state}'"
  end

  failure_message_when_negated do |resource|
    "expected #{resource} not to be running"
  end
end

RSpec::Matchers.define :be_in do |list|
  match do |actual|
    if actual.is_a?(Array)
      actual.all? { |item| list.include?(item) }
    else
      list.include?(actual)
    end
  end

  failure_message do |actual|
    "expected #{actual} to be in #{list}"
  end

  failure_message_when_negated do |actual|
    "expected #{actual} not to be in #{list}"
  end
end

RSpec::Matchers.define :have_encryption_enabled do
  match do |resource|
    if resource.respond_to?(:encryption_enabled?)
      resource.encryption_enabled? == true
    else
      false
    end
  end

  failure_message do |resource|
    "expected #{resource} to have encryption enabled"
  end
end

RSpec::Matchers.define :have_public_access do
  match do |resource|
    if resource.respond_to?(:public_network_access)
      access = resource.public_network_access
      access&.downcase == 'enabled' || access == true
    else
      false
    end
  end

  failure_message do |resource|
    access = resource.respond_to?(:public_network_access) ? resource.public_network_access : 'unknown'
    "expected #{resource} to have public access, but it's '#{access}'"
  end

  failure_message_when_negated do |resource|
    "expected #{resource} not to have public access"
  end
end

RSpec::Matchers.define :have_https_only do
  match do |resource|
    if resource.respond_to?(:https_only?)
      resource.https_only? == true
    else
      false
    end
  end

  failure_message do |resource|
    "expected #{resource} to enforce HTTPS only"
  end
end

RSpec::Matchers.define :have_soft_delete_enabled do
  match do |resource|
    if resource.respond_to?(:soft_delete_enabled?)
      resource.soft_delete_enabled? == true
    else
      false
    end
  end

  failure_message do |resource|
    "expected #{resource} to have soft delete enabled"
  end
end

RSpec::Matchers.define :have_purge_protection do
  match do |resource|
    if resource.respond_to?(:purge_protection_enabled?)
      resource.purge_protection_enabled? == true
    else
      false
    end
  end

  failure_message do |resource|
    "expected #{resource} to have purge protection enabled"
  end
end

RSpec::Matchers.define :have_rbac_authorization do
  match do |resource|
    if resource.respond_to?(:rbac_authorization_enabled?)
      resource.rbac_authorization_enabled? == true
    else
      false
    end
  end

  failure_message do |resource|
    "expected #{resource} to have RBAC authorization enabled"
  end
end

RSpec::Matchers.define :have_subnet do |subnet_name|
  match do |resource|
    if resource.respond_to?(:subnets)
      resource.subnets.any? { |s| s['name'] == subnet_name || s.dig('properties', 'name') == subnet_name }
    else
      false
    end
  end

  failure_message do |resource|
    subnets = resource.respond_to?(:subnets) ? resource.subnets.map { |s| s['name'] }.join(', ') : 'none'
    "expected #{resource} to have subnet '#{subnet_name}', available subnets: #{subnets}"
  end
end

RSpec::Matchers.define :be_sku do |expected_sku|
  match do |resource|
    if resource.respond_to?(:sku_tier)
      resource.sku_tier == expected_sku
    elsif resource.respond_to?(:sku_name)
      resource.sku_name == expected_sku
    else
      false
    end
  end

  failure_message do |resource|
    actual_sku = resource.respond_to?(:sku_tier) ? resource.sku_tier : resource.sku_name
    "expected #{resource} to have SKU '#{expected_sku}', but got '#{actual_sku}'"
  end
end
