#!/bin/bash
#
# RYIS Mac Bootstrap Script
# Idempotent setup for new developer machines
#
# Usage: ./ops/bootstrap/mac_bootstrap.sh
#
# Target: New machine → execution-ready ≤ 2 hours

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Header
echo ""
echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║           RYIS Development Environment Bootstrap             ║"
echo "║                     Version 1.0.0                            ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""

# ============================================================================
# PHASE 1: System Prerequisites
# ============================================================================

log_info "Phase 1: Checking system prerequisites..."

# Check macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    log_error "This script is designed for macOS only"
    exit 1
fi
log_success "macOS detected"

# Check/Install Homebrew
if ! command_exists brew; then
    log_info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add to PATH for this session
    if [[ -f "/opt/homebrew/bin/brew" ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
else
    log_success "Homebrew installed"
fi

# ============================================================================
# PHASE 2: Core Tools
# ============================================================================

log_info "Phase 2: Installing core tools..."

# Git
if ! command_exists git; then
    log_info "Installing git..."
    brew install git
else
    log_success "git installed ($(git --version | cut -d' ' -f3))"
fi

# GitHub CLI
if ! command_exists gh; then
    log_info "Installing GitHub CLI..."
    brew install gh
else
    log_success "gh installed ($(gh --version | head -1 | cut -d' ' -f3))"
fi

# Node.js via nvm or direct
if ! command_exists node; then
    log_info "Installing Node.js via Homebrew..."
    brew install node@20
    brew link node@20
else
    NODE_VERSION=$(node --version)
    log_success "Node.js installed ($NODE_VERSION)"

    # Check version is 20+
    NODE_MAJOR=$(echo $NODE_VERSION | cut -d'.' -f1 | tr -d 'v')
    if [[ $NODE_MAJOR -lt 20 ]]; then
        log_warn "Node.js 20+ recommended. Current: $NODE_VERSION"
    fi
fi

# pnpm
if ! command_exists pnpm; then
    log_info "Installing pnpm..."
    npm install -g pnpm
else
    log_success "pnpm installed ($(pnpm --version))"
fi

# ============================================================================
# PHASE 3: Development Tools
# ============================================================================

log_info "Phase 3: Installing development tools..."

# Supabase CLI
if ! command_exists supabase; then
    log_info "Installing Supabase CLI..."
    brew install supabase/tap/supabase
else
    log_success "Supabase CLI installed ($(supabase --version 2>/dev/null || echo 'version unknown'))"
fi

# EAS CLI
if ! command_exists eas; then
    log_info "Installing EAS CLI..."
    npm install -g eas-cli
else
    log_success "EAS CLI installed"
fi

# Expo CLI
if ! command_exists expo; then
    log_info "Installing Expo CLI..."
    npm install -g expo-cli
else
    log_success "Expo CLI installed"
fi

# watchman (recommended for React Native)
if ! command_exists watchman; then
    log_info "Installing watchman..."
    brew install watchman
else
    log_success "watchman installed"
fi

# jq (JSON processing)
if ! command_exists jq; then
    log_info "Installing jq..."
    brew install jq
else
    log_success "jq installed"
fi

# yq (YAML processing)
if ! command_exists yq; then
    log_info "Installing yq..."
    brew install yq
else
    log_success "yq installed"
fi

# ============================================================================
# PHASE 4: Project Setup
# ============================================================================

log_info "Phase 4: Setting up project..."

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

cd "$PROJECT_ROOT"
log_info "Project root: $PROJECT_ROOT"

# Install dependencies if package.json exists
if [[ -f "package.json" ]]; then
    log_info "Installing project dependencies..."
    pnpm install
    log_success "Dependencies installed"
else
    log_warn "No package.json found - skipping dependency installation"
fi

# ============================================================================
# PHASE 5: Authentication Status
# ============================================================================

log_info "Phase 5: Checking authentication status..."

# GitHub CLI auth
if gh auth status >/dev/null 2>&1; then
    GH_USER=$(gh api user --jq '.login' 2>/dev/null || echo 'unknown')
    log_success "GitHub CLI authenticated as: $GH_USER"
else
    log_warn "GitHub CLI not authenticated. Run: gh auth login"
fi

# EAS auth
EAS_USER=$(eas whoami 2>/dev/null | grep -v "^\*" | head -1 || echo "")
if [[ -n "$EAS_USER" ]]; then
    log_success "EAS authenticated as: $EAS_USER"
else
    log_warn "EAS not authenticated. Run: eas login"
fi

# Supabase auth
if supabase projects list >/dev/null 2>&1; then
    log_success "Supabase CLI authenticated"
else
    log_warn "Supabase CLI not authenticated. Run: supabase login"
fi

# ============================================================================
# PHASE 6: Local Environment
# ============================================================================

log_info "Phase 6: Setting up local environment..."

# Create .env.local if it doesn't exist
if [[ ! -f ".env.local" ]]; then
    log_info "Creating .env.local template..."
    cat > .env.local << 'EOF'
# RYIS Local Environment
# Copy values from 1Password/Bitwarden vault

# Supabase (dev)
SUPABASE_URL=
SUPABASE_ANON_KEY=

# Feature Flags
EXPO_PUBLIC_ENV=development
EOF
    log_success ".env.local created (fill in values from vault)"
else
    log_success ".env.local exists"
fi

# Ensure .env.local is in .gitignore
if [[ -f ".gitignore" ]]; then
    if ! grep -q "^\.env\.local$" .gitignore; then
        echo ".env.local" >> .gitignore
        log_info "Added .env.local to .gitignore"
    fi
fi

# ============================================================================
# PHASE 7: Verification
# ============================================================================

log_info "Phase 7: Running verification..."

# Run doctor script if it exists
if [[ -x "ops/checks/doctor.sh" ]]; then
    log_info "Running doctor checks..."
    ./ops/checks/doctor.sh || true
else
    log_warn "Doctor script not found or not executable"
fi

# ============================================================================
# Summary
# ============================================================================

echo ""
echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║                    Bootstrap Complete                        ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""

log_info "Next steps:"
echo "  1. Authenticate CLIs if not done:"
echo "     - gh auth login"
echo "     - eas login"
echo "     - supabase login"
echo ""
echo "  2. Fill in .env.local with values from password vault"
echo ""
echo "  3. Run doctor to verify setup:"
echo "     make doctor"
echo ""
echo "  4. Start development:"
echo "     pnpm start"
echo ""
