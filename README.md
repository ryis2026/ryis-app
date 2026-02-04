# RYIS

Rating You In Sports - Mobile application for sports performance rating and feedback.

## Quick Start

```bash
# Bootstrap development environment
make setup

# Verify environment
make doctor

# Start development
make dev
```

## Requirements

- macOS (for iOS development)
- Node.js 20+
- pnpm
- Supabase CLI
- EAS CLI (Expo)

## Project Structure

```
ryis-app/
├── ops/                  # Operations plane
│   ├── registry.yaml     # Single source of truth
│   ├── contract_v1.md    # Workspace contract
│   ├── secrets_map.md    # Secret inventory
│   ├── bootstrap/        # Setup scripts
│   └── checks/           # Validation scripts
├── .github/              # CI/CD
├── .claude/context/      # AI assistant context
├── supabase/             # Database
├── docs/                 # Documentation
└── src/                  # Application (TBD)
```

## Commands

| Command | Description |
|---------|-------------|
| `make doctor` | Validate environment |
| `make setup` | Bootstrap development |
| `make dev` | Start dev server |
| `make test` | Run tests |
| `make compliance-test` | Run DS-013 compliance tests |
| `make db-start` | Start local Supabase |
| `make db-push` | Push migrations |

## Environments

| Environment | Branch | EAS Channel |
|-------------|--------|-------------|
| dev | `dev` | dev |
| preview | `release/*` | preview |
| production | `main` | production |

## Documentation

- [Workspace Contract](ops/contract_v1.md)
- [Compliance Test Matrix](docs/compliance/TEST_MATRIX.md)
- [Context Files](.claude/context/)

## License

Proprietary - All rights reserved.
