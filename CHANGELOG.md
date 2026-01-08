# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-01-20

### Added
- Initial release of graphSpec
- RSpec integration with Azure Resource Graph
- Cucumber integration support
- InSpec-like syntax for Azure infrastructure testing
- Resource helpers for Resource Groups, Storage Accounts, Virtual Networks, etc.
- Custom matchers for common Azure assertions
- Comprehensive documentation

### Features
- No Azure SDK dependencies - uses Azure CLI directly
- Simple authentication via `az login`
- Support for both RSpec and Cucumber testing frameworks
- CI/CD friendly
