# RYIS Personas (v1.0)

## Overview

RYIS v1.0 ships with 9 personas (REV-001). Each persona has specific capabilities based on their role and age tier.

## Persona Matrix

| ID | Name | Age Tier | Can Rate | Can Be Rated | Contact Initiation | NIL Eligible |
|----|------|----------|----------|--------------|-------------------|--------------|
| P-002 | Youth Athlete | MINOR_* | ✓ | ✓ | Approved only | 16+ only |
| P-003 | Adult Athlete | ADULT | ✓ | ✓ | ✓ | ✓ |
| P-004 | Youth Coach | ADULT | ✓ | ✓ | Approved to minors | ✓ |
| P-005 | Adult Coach | ADULT | ✓ | ✓ | ✓ | ✓ |
| P-006 | Guardian | ADULT | Limited | ✗ | To linked minors | ✓ |
| P-007 | Scout | ADULT | ✓ | ✗ | Approved to minors | ✓ |
| P-008 | Fan | ANY | Limited | ✗ | Age-restricted | Age-restricted |
| P-009 | Trainer | ADULT | ✓ | ✓ | Approved to minors | ✓ |
| P-010 | Creator | ANY | ✓ | ✓ | Age-restricted | Age-restricted |

## Persona Details

### P-002: Youth Athlete (13-17)

**Description:** Competitive athlete under 18 seeking performance feedback and exposure.

**Capabilities:**
- Create public profile with sport stats
- Receive ratings from coaches, trainers, scouts
- Give ratings to peers
- View public profiles (no guardian gate - REV-002)
- Contact only approved users (guardian approved)

**Restrictions:**
- Cannot initiate contact with adults without guardian approval
- NIL features locked until 16 (REV-003)
- Ad targeting disabled

**Age Tiers:**
- 13-15: MINOR_RESTRICTED
- 16-17: MINOR_STANDARD (NIL unlocked)

---

### P-003: Adult Athlete (18+)

**Description:** Adult competitive athlete seeking performance feedback and opportunities.

**Capabilities:**
- Full profile and rating features
- Unrestricted contact initiation
- NIL marketplace access
- Sponsor connections

**Restrictions:**
- Must use approved contact list for messaging minors (REV-003)

---

### P-004: Youth Coach

**Description:** Coach working with youth athletes.

**Capabilities:**
- Rate youth athletes on performance dimensions
- Build athlete rosters
- Track athlete progress
- Contact guardians directly

**Restrictions:**
- Adult-to-minor contact requires approved list
- Enhanced monitoring on minor interactions

---

### P-005: Adult Coach

**Description:** Coach working with adult athletes.

**Capabilities:**
- Full rating capabilities
- Roster management
- Direct messaging

**Restrictions:**
- Same minor contact restrictions as P-004

---

### P-006: Guardian

**Description:** Parent or legal guardian of a minor athlete.

**Capabilities:**
- Link to one or more minor accounts (REV-004)
- Approve/deny contact requests to linked minors
- View linked minor activity
- Opportunistic consent flow (REV-005)

**Linking Methods (REV-004):**
1. Invite link (minor sends to guardian)
2. QR code (guardian scans from minor's device)
3. Manual entry (guardian enters minor's ID + verification)

**Restrictions:**
- Cannot rate athletes (limited rating for encouragement only)
- Cannot be rated

---

### P-007: Scout

**Description:** Talent scout or recruiter.

**Capabilities:**
- View all public profiles (no guardian gate - REV-002)
- Rate athletes
- Save athletes to watchlists
- Contact athletes (with approval for minors)

**Restrictions:**
- Must use approved contact list for minors
- Enhanced audit logging

---

### P-008: Fan

**Description:** Sports fan following athletes and content.

**Capabilities:**
- View public profiles
- Follow athletes
- Limited rating (engagement only)
- View creator content

**Restrictions:**
- Age-tier restrictions apply (same as user's own tier)
- Cannot contact minors if adult

---

### P-009: Trainer

**Description:** Personal trainer or specialist working with athletes.

**Capabilities:**
- Rate athletes on specialized dimensions
- Create training programs
- Track athlete progress
- Contact athletes (with approval for minors)

**Restrictions:**
- Same minor contact restrictions as coaches

---

### P-010: Creator

**Description:** Content creator in the sports space.

**Capabilities:**
- Create and share sports content
- Build audience/followers
- Rate athletes (as expert commentary)
- Monetize content (age-restricted)

**Restrictions:**
- Age-tier restrictions apply to monetization
- Minor creators (13-17) have restricted features
- NIL features locked until 16 for minor creators

---

## Age Tier Summary

| Tier | Ages | Profile Viewing | Contact | NIL | Ad Targeting |
|------|------|-----------------|---------|-----|--------------|
| BLOCKED | <13 | ✗ | ✗ | ✗ | ✗ |
| MINOR_RESTRICTED | 13-15 | ✓ (no gate) | Approved only | ✗ | ✗ |
| MINOR_STANDARD | 16-17 | ✓ (no gate) | Approved only | ✓ | ✗ |
| ADULT | 18+ | ✓ | ✓ | ✓ | ✓ |

## Cross-Age Contact Rules

1. **Minor → Minor:** Allowed
2. **Minor → Adult:** Allowed
3. **Adult → Minor:** Requires approved contact list (guardian pre-approved)
4. **Guardian → Linked Minor:** Always allowed
