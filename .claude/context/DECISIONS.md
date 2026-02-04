# RYIS Alignment Decisions

This file tracks all frozen decisions that Claude-Code must not contradict.

## Revision Log

### REV-001: Persona Count
**Decision:** 9 personas in v1.0 (P-002 through P-010, including Creator)
**Rationale:** Balanced coverage of all user types without excessive complexity
**Date:** 2026-02-04
**Status:** FROZEN

### REV-002: Public Profile Access
**Decision:** NO guardian gate for public profile viewing (13-15 MINOR_RESTRICTED)
**Rationale:** Public profiles are discoverable; guardian approval only for contact
**Date:** 2026-02-04
**Status:** FROZEN

### REV-003: 16-17 Age Tier
**Decision:** Same contact approval for 16-17 as 13-15, plus NIL/prizes unlocked
**Rationale:** Consistent safety while enabling age-appropriate monetization
**Date:** 2026-02-04
**Status:** FROZEN

### REV-004: Guardian Linking Paths
**Decision:** Guardian linking supports MULTIPLE PATHS (invite link, QR, manual entry)
**Rationale:** Maximize successful guardian linking with multiple friction-appropriate options
**Date:** 2026-02-04
**Status:** FROZEN

### REV-005: Consent Model
**Decision:** Opportunistic consent model (link + consent in single action)
**Rationale:** Reduce friction while maintaining legal compliance
**Date:** 2026-02-04
**Status:** FROZEN

### REV-006: Date of Birth Storage
**Decision:** Full date_of_birth storage, NOT birth_year only
**Rationale:** Required for accurate age tier transitions and compliance auditing
**Date:** 2026-02-04
**Status:** FROZEN

### REV-007: Profile Access Control
**Decision:** RLS-based profile access, NOT REVOKE
**Rationale:** Row-level security is more maintainable and auditable than role revocation
**Date:** 2026-02-04
**Status:** FROZEN

### REV-008: Compliance Enforcement
**Decision:** Launch checklist, NOT feature gate for compliance
**Rationale:** All compliance features must be present at launch; no progressive rollout
**Date:** 2026-02-04
**Status:** FROZEN

### REV-009: Regression Test Suite
**Decision:** 18 continuous regression tests (T-001 through T-018)
**Rationale:** Comprehensive coverage of all DS-013 compliance requirements
**Date:** 2026-02-04
**Status:** FROZEN

---

## Decision Template

```markdown
### REV-XXX: [Title]
**Decision:** [What was decided]
**Rationale:** [Why this decision was made]
**Date:** [Date decided]
**Status:** FROZEN | SUPERSEDED by REV-XXX
```

## How to Add Decisions

1. All significant architectural/compliance decisions must be logged here
2. Decisions can only be superseded, never deleted
3. Superseded decisions must reference their replacement
4. Claude-Code must check this file before proposing conflicting approaches
