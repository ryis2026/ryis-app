# RYIS Workspace Contract v1.0

**Effective Date:** 2026-02-04
**Status:** CHECKPOINT_0 (Pending Approval)
**Authority:** Stephen (Owner)

---

## 1. IDENTITY

| Attribute | Value |
|-----------|-------|
| Workspace Slug | `ryis` |
| Bundle ID | `ai.ryis.app` |
| GitHub Repo | `ryis-app` |
| Environments | `dev`, `prd` |

### 1.1 Resource Naming Pattern

```
{workspace}-{surface}-{env}-{purpose}
```

| Resource | Pattern |
|----------|---------|
| GitHub repo | `ryis-app` |
| Supabase projects | `ryis-supabase-dev`, `ryis-supabase-prd` |
| EAS project | `ryis` |
| EAS channels | `dev`, `preview`, `production` |
| Notion DBs | `OPS.Decisions`, `OPS.Runbook`, `OPS.Registry`, `ENG.MigrationLog`, `PRD.POA` |

### 1.2 Branching Strategy

| Branch | Purpose |
|--------|---------|
| `main` | Production truth |
| `dev` | Integration |
| `release/*` | Staging candidates |
| `hotfix/*` | Production emergencies |

### 1.3 Tagging Convention

| Tag Pattern | Use |
|-------------|-----|
| `app-v{MAJOR}.{MINOR}.{PATCH}` | Mobile releases |
| `db-v{YYYYMMDD}.{NN}` | Migration batches |

### 1.4 Native Modules

Prefix: `ryis-*`

- `ryis-camera`
- `ryis-pose`
- `ryis-ml`
- `ryis-overlay`

---

## 2. ALIGNMENT REVISIONS (FROZEN)

These decisions are locked and must not be contradicted:

| ID | Decision |
|----|----------|
| REV-001 | 9 personas in v1.0 (P-002 through P-010, including Creator) |
| REV-002 | NO guardian gate for public profile viewing (13-15 MINOR_RESTRICTED) |
| REV-003 | Same contact approval for 16-17 as 13-15, plus NIL/prizes unlocked |
| REV-004 | Guardian linking supports MULTIPLE PATHS (invite link, QR, manual entry) |
| REV-005 | Opportunistic consent model (link + consent in single action) |
| REV-006 | Full date_of_birth storage, NOT birth_year only |
| REV-007 | RLS-based profile access, NOT REVOKE |
| REV-008 | Launch checklist, NOT feature gate for compliance |
| REV-009 | 18 continuous regression tests (T-001 through T-018) |

---

## 3. OPS PLANE ARCHITECTURE (5 Layers)

### Layer 1 — IDENTITY
- `ops/registry.yaml` is the SINGLE machine-readable control panel
- All tools read from this file

### Layer 2 — TRUTH (Sources of Truth)

| System | Role | Authority |
|--------|------|-----------|
| GitHub repo | Spine + Config reality | **Authoritative** |
| Supabase DB | Runtime state | Must match repo migrations |
| Expo/EAS | Distribution system | Driven by repo configs |
| Notion | Decisions + Plans | NOT config authority |

**DRIFT RULE:** If Notion and repo disagree on config → repo wins

### Layer 3 — CHANGE
- No direct pushes to `main`
- Schema/RLS changes = migration PR only
- Dashboard hotfixes forbidden (backfill within 24h if emergency)

### Layer 4 — SECURITY (Secrets Boundaries)

| Location | Purpose |
|----------|---------|
| Vault (1Password/Bitwarden) | Creation + master storage |
| GitHub Secrets | CI runtime injection only |
| EAS Secrets | Mobile build injection only |
| Local `.env.local` | Developer runtime only, never committed |

**NO SECRETS** in chat, repo, or Notion

### Layer 5 — VERIFICATION
- New machine → execution-ready ≤ 2 hours
- 18 regression tests for compliance (T-001 through T-018)
- Reproducible builds, reproducible DB, reproducible Notion

---

## 4. CHECKPOINTS

| # | Gate | Description |
|---|------|-------------|
| 0 | Contract + registry approved | No resources created yet |
| 1 | GitHub repo created | Protections enabled |
| 2 | Supabase projects created | Dashboard + CLI linked |
| 3 | EAS initialized | Channels/profiles locked |
| 4 | Notion DBs created | Integration scoped |
| 5 | Acceptance tests pass | ≤2h bootstrap verified |

⛔ **STOP:** Do not proceed past any checkpoint without Stephen's explicit approval

---

## 5. STOP SIGNS

| Sign | Trigger | Action |
|------|---------|--------|
| A | Registry mismatch | STOP, reconcile |
| B | Secrets outside boundaries | ROTATE immediately |
| C | DB changes not in migrations | STOP, backfill |
| D | Compliance tests failing/missing | STOP, add gates |
| E | Environment routing uncertain | STOP, add ENV banner |
| F | Parallel setup before Contract | STOP, reset |

---

## 6. DIVISION OF LABOR

### Stephen Does (Auth Bundle — once, record in registry.yaml):

- [ ] GitHub: Confirm org + owner; authenticate gh; enable 2FA
- [ ] Supabase: Create org + projects in dashboard; get project refs
- [ ] Notion: Create integration token; create root "Ops Plane" page; share with integration
- [ ] Expo/EAS: Log in eas; select account; confirm bundle identifier; confirm Apple team
- [ ] Vault: Create "ryis / Secrets" vault in password manager

### Claude-Code Does (after Auth Bundle):

- [x] Repo scaffolding: ops/, registry file, contracts, templates
- [ ] GitHub Actions, branch protections, labels, issue templates
- [ ] Supabase repo setup: migrations discipline, policy test harness, deploy scripts
- [ ] EAS configuration: eas.json, channel strategy, build workflows
- [ ] Notion: Create DB schemas + templates + mirrored dashboards
- [ ] Local Mac bootstrap: doctor script, environment validation

---

## 7. COMPLIANCE

### Age Tiers

| Tier | Age Range | Restrictions |
|------|-----------|--------------|
| BLOCKED | <13 | Hard block with parent CTA |
| MINOR_RESTRICTED | 13-15 | Guardian approval for contact |
| MINOR_STANDARD | 16-17 | Guardian approval + NIL/prizes unlocked |
| ADULT | 18+ | Full access |

### Personas (v1.0)

9 personas: P-002 through P-010 (including Creator)

### Regression Tests

18 tests (T-001 through T-018) covering:
- Age verification (T-001 to T-005)
- Guardian system (T-006 to T-010)
- Profile privacy (T-011 to T-013)
- Cross-age contact (T-014 to T-016)
- Age-gated features (T-017 to T-018)

---

## 8. ACCEPTANCE CRITERIA

- [ ] New machine → execution-ready ≤ 2 hours via `make setup` + `make doctor`
- [ ] Reproducible builds (EAS profiles locked + CI)
- [ ] Reproducible DB (repo-only migrations; drift detection)
- [ ] Reproducible Notion structure (scriptable DB/templates + mirror)
- [ ] All 18 compliance tests passing
- [ ] `ops/registry.yaml` is single source of truth for Claude-Code

---

## SIGNATURES

**Approved by:** _____________________ (Stephen)
**Date:** _____________________

**Witnessed by:** Claude-Code
**Date:** 2026-02-04

---

*This contract governs all RYIS Ops Plane operations. Changes require a new contract version with explicit approval.*
