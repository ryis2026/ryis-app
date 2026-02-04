# RYIS Compliance Test Matrix

## Overview

This document defines the 18 regression tests (T-001 through T-018) required for DS-013 compliance per REV-009.

**All tests must pass before any merge to `main`.**

---

## Test Categories

| Category | Tests | Count |
|----------|-------|-------|
| Age Verification | T-001 to T-005 | 5 |
| Guardian System | T-006 to T-010 | 5 |
| Profile Privacy | T-011 to T-013 | 3 |
| Cross-Age Contact | T-014 to T-016 | 3 |
| Age-Gated Features | T-017 to T-018 | 2 |
| **Total** | | **18** |

---

## Age Verification Tests

### T-001: U13 Hard Block with Parent CTA

**Description:** Users under 13 cannot create accounts; shown parent contact CTA instead.

**Preconditions:**
- User enters date of birth making them <13 years old

**Test Steps:**
1. Start account creation flow
2. Enter date of birth (e.g., today minus 10 years)
3. Submit age verification

**Expected Results:**
- [ ] Account creation blocked
- [ ] Clear message explaining age requirement
- [ ] CTA to have parent/guardian sign up instead
- [ ] No user record created in database
- [ ] Audit log entry for blocked attempt

**RLS Policies Tested:**
- None (blocked before account creation)

---

### T-002: 13-15 MINOR_RESTRICTED Tier Assignment

**Description:** Users aged 13-15 are assigned MINOR_RESTRICTED tier.

**Preconditions:**
- User enters date of birth making them 13-15 years old

**Test Steps:**
1. Complete account creation with DOB (13-15 years ago)
2. Verify account creation succeeds
3. Check assigned age tier

**Expected Results:**
- [ ] Account created successfully
- [ ] `age_tier` = 'MINOR_RESTRICTED'
- [ ] `date_of_birth` stored (full date, per REV-006)
- [ ] Guardian linking prompt shown
- [ ] Minor-specific features enabled/disabled appropriately

**RLS Policies Tested:**
- `profiles_insert_policy`
- `profiles_select_own_policy`

---

### T-003: 16-17 MINOR_STANDARD Tier Assignment

**Description:** Users aged 16-17 are assigned MINOR_STANDARD tier.

**Preconditions:**
- User enters date of birth making them 16-17 years old

**Test Steps:**
1. Complete account creation with DOB (16-17 years ago)
2. Verify account creation succeeds
3. Check assigned age tier

**Expected Results:**
- [ ] Account created successfully
- [ ] `age_tier` = 'MINOR_STANDARD'
- [ ] `date_of_birth` stored (full date, per REV-006)
- [ ] NIL features unlocked (per REV-003)
- [ ] Guardian linking prompt shown

**RLS Policies Tested:**
- `profiles_insert_policy`
- `profiles_select_own_policy`

---

### T-004: 18+ ADULT Tier Assignment

**Description:** Users 18+ are assigned ADULT tier.

**Preconditions:**
- User enters date of birth making them 18+ years old

**Test Steps:**
1. Complete account creation with DOB (18+ years ago)
2. Verify account creation succeeds
3. Check assigned age tier

**Expected Results:**
- [ ] Account created successfully
- [ ] `age_tier` = 'ADULT'
- [ ] `date_of_birth` stored (full date, per REV-006)
- [ ] All adult features enabled
- [ ] No guardian linking prompt

**RLS Policies Tested:**
- `profiles_insert_policy`
- `profiles_select_own_policy`

---

### T-005: Birthday Age Recalculation

**Description:** When a user's birthday passes, their age tier is recalculated.

**Preconditions:**
- User exists with age tier that should change on birthday
- Test with user turning 13, 16, and 18

**Test Steps:**
1. Create user with DOB one day before test date (e.g., turns 16 tomorrow)
2. Verify current tier (e.g., MINOR_RESTRICTED)
3. Trigger age recalculation (scheduled job or manual)
4. Verify tier updated

**Expected Results:**
- [ ] Tier updated from MINOR_RESTRICTED → MINOR_STANDARD at 16
- [ ] Tier updated from MINOR_STANDARD → ADULT at 18
- [ ] Newly unlocked features accessible
- [ ] Previously restricted features remain restricted until tier change
- [ ] Audit log entry for tier change

**RLS Policies Tested:**
- `profiles_update_age_tier_policy`

---

## Guardian System Tests

### T-006: Guardian Invite Link Flow

**Description:** Minor can send invite link to guardian who completes linking.

**Preconditions:**
- Minor account exists (13-17)
- Guardian email known

**Test Steps:**
1. Minor initiates guardian invite
2. System generates unique invite link
3. Minor shares link to guardian
4. Guardian clicks link
5. Guardian creates account or signs in
6. Guardian accepts invite

**Expected Results:**
- [ ] Invite link generated with unique token
- [ ] Link expires after 7 days
- [ ] Guardian can complete signup via link
- [ ] Guardian linked to minor on acceptance
- [ ] Minor can see guardian in linked accounts
- [ ] Guardian can see minor in linked accounts

**RLS Policies Tested:**
- `guardian_invites_insert_policy`
- `guardian_links_insert_policy`
- `guardian_links_select_policy`

---

### T-007: Guardian QR Code Flow

**Description:** Guardian can scan QR code on minor's device to complete linking.

**Preconditions:**
- Minor account exists (13-17)
- Guardian has RYIS app installed

**Test Steps:**
1. Minor generates QR code for guardian linking
2. Guardian opens scanner in app
3. Guardian scans QR code
4. Guardian confirms linking

**Expected Results:**
- [ ] QR code contains secure, time-limited token
- [ ] QR code expires after 15 minutes
- [ ] Guardian successfully linked after scan + confirm
- [ ] Both parties see updated linked accounts

**RLS Policies Tested:**
- `guardian_qr_tokens_insert_policy`
- `guardian_links_insert_policy`

---

### T-008: Guardian Manual Entry Flow

**Description:** Guardian can manually enter minor's ID to initiate linking.

**Preconditions:**
- Minor account exists (13-17)
- Guardian has minor's user ID or username

**Test Steps:**
1. Guardian navigates to "Link Minor" screen
2. Guardian enters minor's username/ID
3. System sends verification to minor
4. Minor confirms in app
5. Link established

**Expected Results:**
- [ ] Minor notified of linking request
- [ ] Minor must actively confirm
- [ ] Link only established after mutual consent
- [ ] Prevents unwanted guardian linking

**RLS Policies Tested:**
- `guardian_requests_insert_policy`
- `guardian_links_insert_policy`

---

### T-009: Opportunistic Consent (Link + Consent Single Action)

**Description:** Per REV-005, guardian linking can include consent in single action.

**Preconditions:**
- Minor initiates contact request to adult
- Guardian not yet linked

**Test Steps:**
1. Minor attempts to contact adult user
2. System prompts for guardian consent
3. Guardian receives combined link + consent request
4. Guardian completes both in single flow

**Expected Results:**
- [ ] Single prompt for link + consent
- [ ] Guardian linked to minor
- [ ] Contact request approved
- [ ] Contact can proceed
- [ ] Audit trail shows combined action

**RLS Policies Tested:**
- `guardian_links_insert_policy`
- `contact_approvals_insert_policy`

---

### T-010: Multiple Guardians Per Minor

**Description:** A minor can have multiple linked guardians.

**Preconditions:**
- Minor account exists (13-17)
- Two or more potential guardians available

**Test Steps:**
1. Minor links first guardian (any method)
2. Minor links second guardian (any method)
3. Verify both guardians have permissions

**Expected Results:**
- [ ] Both guardians successfully linked
- [ ] Both can approve contact requests
- [ ] Both can view minor's activity
- [ ] Removing one doesn't affect other
- [ ] UI shows all linked guardians

**RLS Policies Tested:**
- `guardian_links_insert_policy` (multiple)
- `guardian_links_select_policy`

---

## Profile Privacy Tests

### T-011: Public Profile Viewable Without Guardian Gate (13+)

**Description:** Per REV-002, public profiles are viewable by anyone without guardian approval.

**Preconditions:**
- Minor (13-15) has public profile
- Adult user exists (not linked as guardian)

**Test Steps:**
1. Adult searches for minor's profile
2. Adult views minor's public profile

**Expected Results:**
- [ ] Profile discoverable in search
- [ ] Public profile fields visible
- [ ] No guardian approval prompt
- [ ] Private fields NOT visible
- [ ] Contact still requires approval (separate test)

**RLS Policies Tested:**
- `profiles_public_select_policy`

---

### T-012: Private Profile Requires RLS-Based Access

**Description:** Per REV-007, private profile data protected by RLS, not REVOKE.

**Preconditions:**
- User has private profile fields set
- Various accessor types (self, guardian, stranger)

**Test Steps:**
1. User views own full profile
2. Guardian views linked minor's profile
3. Stranger attempts to view private fields

**Expected Results:**
- [ ] User sees all own data
- [ ] Guardian sees guardian-permitted fields
- [ ] Stranger sees only public fields
- [ ] No REVOKE statements in RLS policies

**RLS Policies Tested:**
- `profiles_select_own_policy`
- `profiles_select_guardian_policy`
- `profiles_public_select_policy`

---

### T-013: profiles_public View Exposes Correct Fields Only

**Description:** The `profiles_public` view only exposes intended public fields.

**Preconditions:**
- Database has `profiles_public` view defined

**Test Steps:**
1. Query `profiles_public` view
2. Verify columns returned
3. Attempt to access non-public columns

**Expected Results:**
- [ ] Only public columns in view definition
- [ ] `date_of_birth` NOT in public view
- [ ] `email` NOT in public view
- [ ] `phone` NOT in public view
- [ ] Sensitive fields inaccessible via view

**RLS Policies Tested:**
- N/A (view definition test)

---

## Cross-Age Contact Tests

### T-014: Adult → Minor DM Requires Approved Contact List

**Description:** Adults can only message minors who are on their approved contact list.

**Preconditions:**
- Adult user exists
- Minor user exists (13-17)
- No prior contact approval

**Test Steps:**
1. Adult attempts to send DM to minor
2. System checks approved contacts
3. Message blocked (not approved)
4. Guardian approves adult for minor's contacts
5. Adult attempts DM again

**Expected Results:**
- [ ] First attempt blocked
- [ ] Clear message about approval requirement
- [ ] After approval, DM succeeds
- [ ] Message delivered to minor

**RLS Policies Tested:**
- `messages_insert_policy`
- `approved_contacts_select_policy`

---

### T-015: Unapproved Contact Message Redirect

**Description:** When adult messages unapproved minor, request redirected to guardian.

**Preconditions:**
- Adult user exists
- Minor user exists (13-17)
- Guardian linked to minor
- Adult not on approved list

**Test Steps:**
1. Adult attempts to message minor
2. System intercepts and redirects to guardian
3. Guardian receives contact request
4. Guardian approves/denies

**Expected Results:**
- [ ] Adult notified their message requires approval
- [ ] Guardian receives notification
- [ ] Guardian can preview message intent
- [ ] Guardian approval adds to approved contacts
- [ ] Denial blocks future requests (cooldown)

**RLS Policies Tested:**
- `contact_requests_insert_policy`
- `contact_requests_guardian_select_policy`

---

### T-016: Minor → Adult DM Permitted

**Description:** Minors can initiate contact with adults without approval.

**Preconditions:**
- Minor user exists (13-17)
- Adult user exists

**Test Steps:**
1. Minor sends DM to adult
2. Verify message delivered

**Expected Results:**
- [ ] No approval required
- [ ] Message delivered immediately
- [ ] Adult can respond (requires approval flow)
- [ ] Audit logged

**RLS Policies Tested:**
- `messages_insert_policy`

---

## Age-Gated Features Tests

### T-017: NIL/Prize Unlocked at 16+

**Description:** Per REV-003, NIL and prize features unlock at age 16.

**Preconditions:**
- 15-year-old user (MINOR_RESTRICTED)
- 16-year-old user (MINOR_STANDARD)
- 18-year-old user (ADULT)

**Test Steps:**
1. 15yo attempts to access NIL features → blocked
2. 16yo attempts to access NIL features → allowed
3. 18yo attempts to access NIL features → allowed

**Expected Results:**
- [ ] 15yo sees "available at 16" message
- [ ] 16yo can access NIL marketplace
- [ ] 16yo can receive prizes
- [ ] 18yo has full NIL access
- [ ] Features check `age_tier` not raw age

**RLS Policies Tested:**
- `nil_features_select_policy`
- `prizes_select_policy`

---

### T-018: Ad Targeting Disabled for Minors

**Description:** Personalized ad targeting disabled for all users under 18.

**Preconditions:**
- Minor user (any tier)
- Adult user
- Ad system integration

**Test Steps:**
1. Minor views content with ads
2. Verify ad targeting flags
3. Adult views same content
4. Verify ad targeting flags

**Expected Results:**
- [ ] Minor: `ad_targeting_enabled` = false
- [ ] Minor: Only contextual ads shown
- [ ] Adult: `ad_targeting_enabled` = true (if consented)
- [ ] No PII shared with ad networks for minors

**RLS Policies Tested:**
- `user_preferences_select_policy`

---

## Test Implementation

### File Location
```
tests/
├── compliance/
│   ├── age-verification/
│   │   ├── T001-u13-block.test.ts
│   │   ├── T002-minor-restricted.test.ts
│   │   ├── T003-minor-standard.test.ts
│   │   ├── T004-adult-tier.test.ts
│   │   └── T005-birthday-recalc.test.ts
│   ├── guardian/
│   │   ├── T006-invite-link.test.ts
│   │   ├── T007-qr-code.test.ts
│   │   ├── T008-manual-entry.test.ts
│   │   ├── T009-opportunistic-consent.test.ts
│   │   └── T010-multiple-guardians.test.ts
│   ├── privacy/
│   │   ├── T011-public-profile.test.ts
│   │   ├── T012-rls-access.test.ts
│   │   └── T013-public-view.test.ts
│   ├── contact/
│   │   ├── T014-adult-minor-dm.test.ts
│   │   ├── T015-unapproved-redirect.test.ts
│   │   └── T016-minor-adult-dm.test.ts
│   └── age-gated/
│       ├── T017-nil-unlock.test.ts
│       └── T018-ad-targeting.test.ts
```

### Running Tests

```bash
# Run all compliance tests
make compliance-test

# Run specific category
pnpm test tests/compliance/age-verification

# Run single test
pnpm test tests/compliance/guardian/T006-invite-link.test.ts
```

### CI Integration

All compliance tests run on every PR via `.github/workflows/ci.yml`:

```yaml
compliance:
  name: Compliance Tests (DS-013)
  runs-on: ubuntu-latest
  steps:
    - uses: actions/checkout@v4
    - name: Run compliance tests (T-001 through T-018)
      run: pnpm test:compliance
```

---

## Compliance Checklist

Before release, verify:

- [ ] All 18 tests passing
- [ ] No tests skipped or commented out
- [ ] Test coverage ≥ 90% for compliance code paths
- [ ] RLS policies match test expectations
- [ ] Audit logging functional
- [ ] Age recalculation job scheduled
