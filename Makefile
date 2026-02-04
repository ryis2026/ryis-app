# ═══════════════════════════════════════════════════════════════════════════════
# RYIS Makefile — Unified CLI for Ops Plane
# ═══════════════════════════════════════════════════════════════════════════════
#
# Usage: make <target>
#
# Core commands:
#   make doctor    - Validate environment
#   make setup     - Bootstrap development environment
#   make dev       - Start development server
#
# ═══════════════════════════════════════════════════════════════════════════════

.PHONY: help doctor setup dev lint test typecheck build clean \
        db-start db-stop db-reset db-diff db-push db-pull db-test db-migrate \
        eas-build eas-update eas-submit \
        compliance-test check-drift \
        notion-sync

# Default target
.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[1;33m
NC := \033[0m

# ═══════════════════════════════════════════════════════════════════════════════
# HELP
# ═══════════════════════════════════════════════════════════════════════════════

help: ## Show this help message
	@echo ""
	@echo "╔═══════════════════════════════════════════════════════════════╗"
	@echo "║                    RYIS Makefile                             ║"
	@echo "╚═══════════════════════════════════════════════════════════════╝"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(BLUE)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""

# ═══════════════════════════════════════════════════════════════════════════════
# ENVIRONMENT
# ═══════════════════════════════════════════════════════════════════════════════

doctor: ## Validate development environment
	@./ops/checks/doctor.sh

setup: ## Bootstrap development environment (idempotent)
	@./ops/bootstrap/mac_bootstrap.sh

check-drift: ## Check for schema drift against remote DB
	@./ops/checks/schema_diff.sh $(ENV)

# ═══════════════════════════════════════════════════════════════════════════════
# DEVELOPMENT
# ═══════════════════════════════════════════════════════════════════════════════

dev: ## Start Expo development server
	@pnpm start

dev-ios: ## Start development on iOS simulator
	@pnpm ios

dev-android: ## Start development on Android emulator
	@pnpm android

# ═══════════════════════════════════════════════════════════════════════════════
# CODE QUALITY
# ═══════════════════════════════════════════════════════════════════════════════

lint: ## Run ESLint
	@pnpm lint

lint-fix: ## Run ESLint with auto-fix
	@pnpm lint --fix

typecheck: ## Run TypeScript type checking
	@pnpm typecheck

format: ## Format code with Prettier
	@pnpm format

format-check: ## Check code formatting
	@pnpm format:check

# ═══════════════════════════════════════════════════════════════════════════════
# TESTING
# ═══════════════════════════════════════════════════════════════════════════════

test: ## Run all tests
	@pnpm test

test-watch: ## Run tests in watch mode
	@pnpm test --watch

test-coverage: ## Run tests with coverage
	@pnpm test --coverage

compliance-test: ## Run DS-013 compliance tests (T-001 through T-018)
	@pnpm test:compliance

# ═══════════════════════════════════════════════════════════════════════════════
# DATABASE (Supabase)
# ═══════════════════════════════════════════════════════════════════════════════

db-start: ## Start local Supabase instance
	@supabase start

db-stop: ## Stop local Supabase instance
	@supabase stop

db-reset: ## Reset local database (destructive!)
	@supabase db reset

db-status: ## Show Supabase status
	@supabase status

db-diff: ## Show schema diff against remote
	@supabase db diff

db-push: ## Push migrations to linked project
	@supabase db push

db-pull: ## Pull remote schema changes
	@supabase db pull

db-test: ## Run database tests (pgTAP)
	@supabase test db

db-migrate: ## Create new migration
	@read -p "Migration name: " name; \
	supabase migration new $$name

db-link-dev: ## Link to dev Supabase project
	@supabase link --project-ref $$(yq '.environments[] | select(.name == "dev") | .supabase_ref' ops/registry.yaml)

db-link-prd: ## Link to prd Supabase project
	@supabase link --project-ref $$(yq '.environments[] | select(.name == "prd") | .supabase_ref' ops/registry.yaml)

# ═══════════════════════════════════════════════════════════════════════════════
# EAS (Expo Application Services)
# ═══════════════════════════════════════════════════════════════════════════════

eas-build-dev: ## Build development client
	@eas build --profile development --platform all

eas-build-preview: ## Build preview for testing
	@eas build --profile preview --platform all

eas-build-prod: ## Build production release
	@eas build --profile production --platform all

eas-build-ios: ## Build for iOS only
	@eas build --profile $(PROFILE) --platform ios

eas-build-android: ## Build for Android only
	@eas build --profile $(PROFILE) --platform android

eas-update: ## Publish OTA update
	@eas update --channel $(CHANNEL) --message "$(MESSAGE)"

eas-update-dev: ## Publish update to dev channel
	@eas update --channel dev --message "$(MESSAGE)"

eas-update-preview: ## Publish update to preview channel
	@eas update --channel preview --message "$(MESSAGE)"

eas-update-prod: ## Publish update to production channel
	@eas update --channel production --message "$(MESSAGE)"

eas-submit-ios: ## Submit iOS build to App Store
	@eas submit --platform ios

eas-submit-android: ## Submit Android build to Play Store
	@eas submit --platform android

# ═══════════════════════════════════════════════════════════════════════════════
# BUILD
# ═══════════════════════════════════════════════════════════════════════════════

build: ## Build the application
	@pnpm build

build-web: ## Build for web (if applicable)
	@pnpm build:web

# ═══════════════════════════════════════════════════════════════════════════════
# CLEANUP
# ═══════════════════════════════════════════════════════════════════════════════

clean: ## Clean build artifacts
	@rm -rf node_modules/.cache
	@rm -rf .expo
	@rm -rf dist
	@echo "$(GREEN)Cleaned build artifacts$(NC)"

clean-all: ## Clean everything including node_modules
	@rm -rf node_modules
	@rm -rf .expo
	@rm -rf dist
	@echo "$(GREEN)Cleaned all artifacts$(NC)"
	@echo "$(YELLOW)Run 'pnpm install' to restore dependencies$(NC)"

# ═══════════════════════════════════════════════════════════════════════════════
# CI/CD HELPERS
# ═══════════════════════════════════════════════════════════════════════════════

ci: lint typecheck test ## Run all CI checks

ci-full: lint typecheck test compliance-test db-test ## Run all CI checks including compliance

# ═══════════════════════════════════════════════════════════════════════════════
# REGISTRY
# ═══════════════════════════════════════════════════════════════════════════════

registry-validate: ## Validate registry.yaml
	@yq '.' ops/registry.yaml > /dev/null && echo "$(GREEN)Registry valid$(NC)"

registry-show: ## Display current registry
	@yq '.' ops/registry.yaml
