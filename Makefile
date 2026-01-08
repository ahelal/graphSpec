.PHONY: help install build test clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

install: ## Install gem dependencies
	bundle install

build: ## Build the gem
	gem build graph_spec.gemspec

install-gem: build ## Build and install gem locally
	gem install graph_spec-*.gem

test: ## Run tests locally (requires Ruby and az CLI)
	bundle exec rspec

clean: ## Clean build artifacts
	rm -f *.gem
	rm -rf pkg/

publish: build ## Publish gem to RubyGems
	gem push graph_spec-*.gem

tag: ## Create a git tag for the current version
	@git tag -a v$(shell ruby -r ./lib/graph_spec/version.rb -e 'puts GraphSpec::VERSION') -m "Release v$(shell ruby -r ./lib/graph_spec/version.rb -e 'puts GraphSpec::VERSION')"
	@git push --tags
