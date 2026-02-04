#!/bin/bash
#
# RYIS Schema Drift Detector
# Compares local migrations against remote Supabase project
#
# Usage: ./ops/checks/schema_diff.sh [dev|prd]
#
# Exit codes:
#   0 - No drift detected
#   1 - Drift detected or error

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Default to dev
ENV="${1:-dev}"

# Validate environment
if [[ "$ENV" != "dev" && "$ENV" != "prd" ]]; then
    echo -e "${RED}Error: Invalid environment '$ENV'. Use 'dev' or 'prd'${NC}"
    exit 1
fi

echo ""
echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║               RYIS Schema Drift Detector                     ║"
echo "║                  Environment: $ENV                              ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""

# Get project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_ROOT"

# Check prerequisites
if ! command -v supabase >/dev/null 2>&1; then
    echo -e "${RED}Error: Supabase CLI not installed${NC}"
    exit 1
fi

if ! command -v yq >/dev/null 2>&1; then
    echo -e "${RED}Error: yq not installed${NC}"
    exit 1
fi

# Get project ref from registry
echo -e "${BLUE}Reading registry...${NC}"

if [[ ! -f "ops/registry.yaml" ]]; then
    echo -e "${RED}Error: ops/registry.yaml not found${NC}"
    exit 1
fi

# Find the environment in the array
PROJECT_REF=$(yq ".environments[] | select(.name == \"$ENV\") | .supabase_ref" ops/registry.yaml)

if [[ -z "$PROJECT_REF" || "$PROJECT_REF" == "null" || "$PROJECT_REF" == "<PENDING>" ]]; then
    echo -e "${YELLOW}Warning: Supabase project ref not set for $ENV environment${NC}"
    echo -e "${YELLOW}Run 'supabase link' after creating the project${NC}"
    exit 0
fi

echo -e "${GREEN}Project ref: $PROJECT_REF${NC}"

# Link to project (if not already linked)
echo -e "\n${BLUE}Linking to Supabase project...${NC}"
supabase link --project-ref "$PROJECT_REF" 2>/dev/null || true

# Run diff
echo -e "\n${BLUE}Checking for schema drift...${NC}"
echo ""

DIFF_OUTPUT=$(supabase db diff 2>&1) || true

if [[ -z "$DIFF_OUTPUT" || "$DIFF_OUTPUT" == *"No changes"* ]]; then
    echo -e "${GREEN}✓ No schema drift detected${NC}"
    echo ""
    echo "Local migrations match remote database."
    exit 0
else
    echo -e "${RED}✗ Schema drift detected!${NC}"
    echo ""
    echo "The following changes exist in the remote database but not in local migrations:"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "$DIFF_OUTPUT"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo -e "${YELLOW}STOP SIGN C: DB changes not represented as migrations${NC}"
    echo ""
    echo "To fix:"
    echo "  1. Run: supabase db diff -f <migration_name>"
    echo "  2. Review the generated migration"
    echo "  3. Create a PR with the migration"
    echo ""
    exit 1
fi
