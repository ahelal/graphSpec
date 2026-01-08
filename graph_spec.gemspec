# frozen_string_literal: true

require_relative 'lib/graph_spec/version'

Gem::Specification.new do |spec|
  spec.name          = 'graph_spec'
  spec.version       = GraphSpec::VERSION
  spec.authors       = ['Adham']
  spec.email         = ['your.email@example.com']

  spec.summary       = 'BDD-style testing framework for Azure Resource Graph queries'
  spec.description   = 'A simple, InSpec-like Ruby testing framework for Azure infrastructure using Azure Resource Graph and RSpec'
  spec.homepage      = 'https://github.com/ahelal/graphSpec'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 2.6.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  spec.files = Dir.glob([
    'lib/**/*.rb',
    'bin/graph_spec',
    'README.md',
    'LICENSE'
  ])
  
  spec.bindir = 'bin'
  spec.executables = ['graph_spec']
  spec.require_paths = ['lib']

  # Runtime dependencies
  spec.add_runtime_dependency 'rspec', '~> 3.0'
  spec.add_runtime_dependency 'rspec-its', '~> 1.3'
  spec.add_runtime_dependency 'dotenv', '~> 2.8'

  # Optional dependencies for Cucumber support
  spec.add_development_dependency 'cucumber', '~> 8.0'
end
