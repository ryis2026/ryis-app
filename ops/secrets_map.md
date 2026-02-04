# RYIS Secrets Map

**Version:** 1.0.0
**Last Updated:** 2026-02-04
**Status:** CHECKPOINT_0

---

## Purpose

This document maps secret **names** (not values) to their approved storage locations and injection points. It serves as the authoritative reference for secrets governance.

⚠️ **WARNING:** This file must NEVER contain actual secret values. Only secret names and their locations.

---

## Secrets Boundaries

| Location | Purpose | Access |
|----------|---------|--------|
| **Vault** (1Password/Bitwarden) | Creation + master storage | Stephen only |
| **GitHub Secrets** | CI runtime injection | GitHub Actions |
| **EAS Secrets** | Mobile build injection | EAS Build |
| **Local `.env.local`** | Developer runtime | Local dev only |

### Forbidden Locations

❌ Chat conversations
❌ Git repository (committed files)
❌ Notion pages
❌ Screenshots
❌ Logs or error messages

---

## Secret Inventory

### Supabase

| Secret Name | Vault | GitHub Secrets | EAS Secrets | .env.local |
|-------------|:-----:|:--------------:|:-----------:|:----------:|
| `SUPABASE_URL_DEV` | ✓ | ✓ | ✓ | ✓ |
| `SUPABASE_URL_PRD` | ✓ | ✓ | ✓ | — |
| `SUPABASE_ANON_KEY_DEV` | ✓ | ✓ | ✓ | ✓ |
| `SUPABASE_ANON_KEY_PRD` | ✓ | ✓ | ✓ | — |
| `SUPABASE_SERVICE_ROLE_KEY_DEV` | ✓ | ✓ | — | — |
| `SUPABASE_SERVICE_ROLE_KEY_PRD` | ✓ | ✓ | — | — |
| `SUPABASE_DB_PASSWORD_DEV` | ✓ | — | — | — |
| `SUPABASE_DB_PASSWORD_PRD` | ✓ | — | — | — |

### Expo/EAS

| Secret Name | Vault | GitHub Secrets | EAS Secrets | .env.local |
|-------------|:-----:|:--------------:|:-----------:|:----------:|
| `EXPO_TOKEN` | ✓ | ✓ | — | — |
| `EAS_BUILD_PROFILE` | — | ✓ | — | — |

### Apple (iOS Distribution)

| Secret Name | Vault | GitHub Secrets | EAS Secrets | .env.local |
|-------------|:-----:|:--------------:|:-----------:|:----------:|
| `APPLE_TEAM_ID` | ✓ | ✓ | ✓ | — |
| `APPLE_API_KEY_ID` | ✓ | ✓ | — | — |
| `APPLE_API_KEY_ISSUER_ID` | ✓ | ✓ | — | — |
| `APPLE_API_KEY_P8` | ✓ | ✓ | — | — |

### Google (Android Distribution)

| Secret Name | Vault | GitHub Secrets | EAS Secrets | .env.local |
|-------------|:-----:|:--------------:|:-----------:|:----------:|
| `GOOGLE_SERVICE_ACCOUNT_KEY` | ✓ | ✓ | — | — |

### Notion

| Secret Name | Vault | GitHub Secrets | EAS Secrets | .env.local |
|-------------|:-----:|:--------------:|:-----------:|:----------:|
| `NOTION_INTEGRATION_TOKEN` | ✓ | ✓ | — | — |

### GitHub

| Secret Name | Vault | GitHub Secrets | EAS Secrets | .env.local |
|-------------|:-----:|:--------------:|:-----------:|:----------:|
| `GH_PAT` (Personal Access Token) | ✓ | — | — | ✓ |

---

## Environment-Specific Injection

### GitHub Environments

| Environment | Secrets Injected |
|-------------|------------------|
| `dev` | `*_DEV` variants |
| `prd` | `*_PRD` variants |

### EAS Build Profiles

| Profile | Secrets Injected |
|---------|------------------|
| `development` | `*_DEV` variants |
| `preview` | `*_DEV` variants |
| `production` | `*_PRD` variants |

---

## Rotation Policy

| Secret Type | Rotation Frequency | Trigger |
|-------------|-------------------|---------|
| Service Role Keys | Quarterly | Or on compromise |
| API Keys | Annually | Or on compromise |
| Database Passwords | Annually | Or on compromise |
| Integration Tokens | Annually | Or on compromise |

### Rotation Procedure

1. Generate new secret in source system
2. Update Vault entry
3. Update GitHub Secrets via `gh secret set`
4. Update EAS Secrets via `eas secret:push`
5. Verify CI/CD pipelines pass
6. Revoke old secret in source system
7. Log rotation in OPS.Runbook

---

## Incident Response

If a secret is found outside approved boundaries:

1. **STOP** all operations
2. **ROTATE** the compromised secret immediately
3. **AUDIT** access logs for unauthorized usage
4. **DOCUMENT** in OPS.Decisions as incident
5. **REVIEW** how the leak occurred
6. **UPDATE** procedures to prevent recurrence

---

## Verification Checklist

Before each checkpoint:

- [ ] All secrets in Vault have corresponding entries in this map
- [ ] GitHub Secrets match this map for each environment
- [ ] EAS Secrets match this map for each build profile
- [ ] No secrets exist in repo history (use `git secrets --scan`)
- [ ] No secrets in Notion pages
- [ ] `.env.local` is in `.gitignore`

---

## Changelog

| Date | Change | Author |
|------|--------|--------|
| 2026-02-04 | Initial secrets map created | Claude-Code |

---

*This document is governed by the RYIS Workspace Contract v1.0*
