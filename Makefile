.DEFAULT_GOAL := help
.PHONY: help test bump shopify

help: ## List the available targets
	@awk -F ':.*## ' '/^[a-z-]+:.*## /{printf "  make %-8s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

test: ## Run what CI runs: frozen install, wasm and TS build, Rust tests, JS tests, updater build
	pnpm install --frozen-lockfile
	pnpm test
	CARGO_BUILD_WARNINGS=deny cargo build --locked --manifest-path updater/Cargo.toml

bump: ## Bump all pnpm and Cargo dependencies to their latest versions
	pnpm up -L '!@types/node'
	cargo update
	cargo update --manifest-path updater/Cargo.toml

shopify: ## Update src/shopify_liquid_objects.rs from Shopify and list what was added or removed
	cargo run --locked --manifest-path updater/Cargo.toml
	@echo
	@bash scripts/shopify-changes.sh
