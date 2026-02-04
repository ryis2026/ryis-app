# CLAUDE.md - RYIS Project Context

This file provides context for Claude Code when working on the RYIS codebase.

## Project Overview

RYIS (Rating You In Sports) is a mobile application for sports performance rating and feedback. It serves 9 personas (athletes, coaches, guardians, scouts, fans, trainers, creators) with strict DS-013 compliance for minor protection.

## Quick Reference

| Key | Value |
|-----|-------|
| Bundle ID | `ai.ryis.app` |
| Workspace | `ryis` |
| Environments | `dev`, `prd` |
| Personas | 9 (P-002 to P-010) |
| Compliance Tests | 18 (T-001 to T-018) |

## Critical Files

- `ops/registry.yaml` - **SINGLE SOURCE OF TRUTH** for all IDs and configuration
- `ops/contract_v1.md` - Workspace contract with frozen decisions
- `ops/secrets_map.md` - Secret inventory (names only, never values)
- `.claude/context/` - Detailed context files for Claude Code

## Frozen Decisions (DO NOT CONTRADICT)

| ID | Decision |
|----|----------|
| REV-001 | 9 personas in v1.0 |
| REV-002 | NO guardian gate for public profile viewing |
| REV-003 | 16-17 same contact approval + NIL unlocked |
| REV-004 | Multiple guardian linking paths |
| REV-005 | Opportunistic consent model |
| REV-006 | Full date_of_birth storage |
| REV-007 | RLS-based profile access |
| REV-008 | Launch checklist, not feature gate |
| REV-009 | 18 continuous regression tests |

## Age Tiers

| Tier | Ages | Key Restrictions |
|------|------|------------------|
| BLOCKED | <13 | Cannot create account |
| MINOR_RESTRICTED | 13-15 | Guardian approval for contact, no NIL |
| MINOR_STANDARD | 16-17 | Guardian approval for contact, NIL enabled |
| ADULT | 18+ | Full access |

## Common Commands

```bash
make doctor       # Validate environment
make dev          # Start development server
make test         # Run tests
make compliance-test  # Run DS-013 tests
make db-start     # Start local Supabase
make db-push      # Push migrations
```

## Stop Signs

Before making changes, check for:

1. **Registry mismatch** - IDs must match `ops/registry.yaml`
2. **Secrets outside boundaries** - Never in repo/chat/Notion
3. **DB changes without migrations** - All schema changes via migration PRs
4. **Failing compliance tests** - T-001 through T-018 must pass
5. **Environment routing uncertainty** - Always verify ENV banner

## Directory Structure

```
ryis-app/
├── ops/              # Ops plane (registry, contracts, scripts)
├── .github/          # CI/CD workflows and templates
├── .claude/context/  # Claude Code context files
├── supabase/         # Database migrations and functions
├── docs/             # Documentation
└── src/              # Application source (TBD)
```

## Before You Code

1. Read `.claude/context/DECISIONS.md` for frozen decisions
2. Check `ops/registry.yaml` for current configuration
3. Verify your changes don't contradict alignment revisions
4. Ensure compliance tests will pass

## Getting Help

- Stack details: `.claude/context/STACK.md`
- Personas: `.claude/context/PERSONAS.md`
- Business context: `.claude/context/VENTURE.md`
- Compliance tests: `docs/compliance/TEST_MATRIX.md`
