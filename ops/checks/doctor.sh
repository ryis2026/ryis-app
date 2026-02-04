#!/bin/bash
#
# RYIS Doctor Script
# Validates development environment and project configuration
#
# Usage: ./ops/checks/doctor.sh
#        make doctor
#
# Exit codes:
#   0 - All checks passed
#   1 - Critical checks failed
#   2 - Warnings present but functional

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Counters
PASS=0
WARN=0
FAIL=0

# Logging
check_pass() { echo -e "${GREEN}✓${NC} $1"; ((PASS++)); }
check_warn() { echo -e "${YELLOW}⚠${NC} $1"; ((WARN++)); }
check_fail() { echo -e "${RED}✗${NC} $1"; ((FAIL++)); }
section() { echo -e "\n${BLUE}═══ $1 ═══${NC}"; }

# Header
echo ""
echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║                  RYIS Environment Doctor                     ║"
echo "║                     Version 1.0.0                            ║"
echo "╚═══════════════════════════════════════════════════════════════╝"

# Get project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_ROOT"

# ============================================================================
section "System Tools"
# ============================================================================

# Node.js
if command -v node >/dev/null 2>&1; then
    NODE_VERSION=$(node --version)
    NODE_MAJOR=$(echo $NODE_VERSION | cut -d'.' -f1 | tr -d 'v')
    if [[ $NODE_MAJOR -ge 20 ]]; then
        check_pass "Node.js $NODE_VERSION"
    else
        check_warn "Node.js $NODE_VERSION (20+ recommended)"
    fi
else
    check_fail "Node.js not installed"
fi

# pnpm
if command -v pnpm >/dev/null 2>&1; then
    check_pass "pnpm $(pnpm --version)"
else
    check_fail "pnpm not installed"
fi

# Git
if command -v git >/dev/null 2>&1; then
    check_pass "git $(git --version | cut -d' ' -f3)"
else
    check_fail "git not installed"
fi

# ============================================================================
section "CLI Tools"
# ============================================================================

# GitHub CLI
if command -v gh >/dev/null 2>&1; then
    if gh auth status >/dev/null 2>&1; then
        GH_USER=$(gh api user --jq '.login' 2>/dev/null || echo 'authenticated')
        check_pass "gh authenticated ($GH_USER)"
    else
        check_warn "gh installed but not authenticated"
    fi
else
    check_fail "gh (GitHub CLI) not installed"
fi

# Supabase CLI
if command -v supabase >/dev/null 2>&1; then
    if supabase projects list >/dev/null 2>&1; then
        check_pass "supabase authenticated"
    else
        check_warn "supabase installed but not authenticated"
    fi
else
    check_fail "supabase CLI not installed"
fi

# EAS CLI
if command -v eas >/dev/null 2>&1; then
    EAS_USER=$(eas whoami 2>/dev/null | grep -v "^\*" | head -1 || echo "")
    if [[ -n "$EAS_USER" ]]; then
        check_pass "eas authenticated ($EAS_USER)"
    else
        check_warn "eas installed but not authenticated"
    fi
else
    check_fail "eas CLI not installed"
fi

# ============================================================================
section "Project Structure"
# ============================================================================

# ops/registry.yaml
if [[ -f "ops/registry.yaml" ]]; then
    check_pass "ops/registry.yaml exists"
else
    check_fail "ops/registry.yaml missing"
fi

# ops/contract_v1.md
if [[ -f "ops/contract_v1.md" ]]; then
    check_pass "ops/contract_v1.md exists"
else
    check_fail "ops/contract_v1.md missing"
fi

# ops/secrets_map.md
if [[ -f "ops/secrets_map.md" ]]; then
    check_pass "ops/secrets_map.md exists"
else
    check_fail "ops/secrets_map.md missing"
fi

# .claude/context/
if [[ -d ".claude/context" ]]; then
    CONTEXT_FILES=$(ls -1 .claude/context/*.md 2>/dev/null | wc -l | tr -d ' ')
    if [[ $CONTEXT_FILES -ge 4 ]]; then
        check_pass ".claude/context/ has $CONTEXT_FILES context files"
    else
        check_warn ".claude/context/ has only $CONTEXT_FILES files (expected 4+)"
    fi
else
    check_fail ".claude/context/ directory missing"
fi

# package.json
if [[ -f "package.json" ]]; then
    check_pass "package.json exists"
else
    check_warn "package.json missing (not yet initialized)"
fi

# ============================================================================
section "Environment Configuration"
# ============================================================================

# .env.local
if [[ -f ".env.local" ]]; then
    # Check for required vars (without exposing values)
    if grep -q "SUPABASE_URL=" .env.local && grep -q "SUPABASE_ANON_KEY=" .env.local; then
        # Check if they have values
        SUPA_URL=$(grep "^SUPABASE_URL=" .env.local | cut -d'=' -f2)
        if [[ -n "$SUPA_URL" && "$SUPA_URL" != "" ]]; then
            check_pass ".env.local has Supabase configuration"
        else
            check_warn ".env.local exists but Supabase values not set"
        fi
    else
        check_warn ".env.local missing required variables"
    fi
else
    check_warn ".env.local not found (copy from vault)"
fi

# .gitignore includes .env.local
if [[ -f ".gitignore" ]]; then
    if grep -q "\.env\.local" .gitignore; then
        check_pass ".env.local is in .gitignore"
    else
        check_fail ".env.local NOT in .gitignore (security risk!)"
    fi
else
    check_warn ".gitignore not found"
fi

# ============================================================================
section "Registry Validation"
# ============================================================================

if [[ -f "ops/registry.yaml" ]] && command -v yq >/dev/null 2>&1; then
    # Check workspace slug
    SLUG=$(yq '.workspace.slug' ops/registry.yaml 2>/dev/null)
    if [[ "$SLUG" == "ryis" ]]; then
        check_pass "Registry workspace.slug = ryis"
    else
        check_fail "Registry workspace.slug mismatch: $SLUG"
    fi

    # Check bundle_id
    BUNDLE=$(yq '.workspace.bundle_id' ops/registry.yaml 2>/dev/null)
    if [[ "$BUNDLE" == "ai.ryis.app" ]]; then
        check_pass "Registry bundle_id = ai.ryis.app"
    else
        check_fail "Registry bundle_id mismatch: $BUNDLE"
    fi

    # Check persona count
    PERSONA_COUNT=$(yq '.personas.count' ops/registry.yaml 2>/dev/null)
    if [[ "$PERSONA_COUNT" == "9" ]]; then
        check_pass "Registry personas.count = 9 (REV-001)"
    else
        check_fail "Registry personas.count mismatch: $PERSONA_COUNT (expected 9)"
    fi

    # Check regression test count
    TEST_COUNT=$(yq '.compliance.regression_tests' ops/registry.yaml 2>/dev/null)
    if [[ "$TEST_COUNT" == "18" ]]; then
        check_pass "Registry compliance tests = 18 (REV-009)"
    else
        check_fail "Registry test count mismatch: $TEST_COUNT (expected 18)"
    fi
elif [[ ! -f "ops/registry.yaml" ]]; then
    check_fail "Cannot validate registry (file missing)"
else
    check_warn "Cannot validate registry (yq not installed)"
fi

# ============================================================================
section "Security Checks"
# ============================================================================

# Check for secrets in repo
if command -v git >/dev/null 2>&1 && [[ -d ".git" ]]; then
    # Check for common secret patterns in tracked files
    SECRET_PATTERNS="SUPABASE_SERVICE_ROLE|API_KEY|SECRET_KEY|PRIVATE_KEY|PASSWORD"
    if git grep -l -E "$SECRET_PATTERNS" -- '*.ts' '*.tsx' '*.js' '*.json' '*.yaml' '*.yml' 2>/dev/null | grep -v ".env" | head -1 > /dev/null; then
        check_warn "Potential secrets found in tracked files - review recommended"
    else
        check_pass "No obvious secrets in tracked files"
    fi
else
    check_warn "Cannot check for secrets (not a git repo)"
fi

# ============================================================================
section "Summary"
# ============================================================================

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "Results: ${GREEN}$PASS passed${NC}, ${YELLOW}$WARN warnings${NC}, ${RED}$FAIL failed${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [[ $FAIL -gt 0 ]]; then
    echo -e "\n${RED}Environment has critical issues. Fix before proceeding.${NC}"
    exit 1
elif [[ $WARN -gt 0 ]]; then
    echo -e "\n${YELLOW}Environment functional but has warnings.${NC}"
    exit 0
else
    echo -e "\n${GREEN}Environment is fully configured!${NC}"
    exit 0
fi
