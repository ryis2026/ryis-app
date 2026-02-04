---
name: Database Migration
about: Track a database schema change
title: '[MIGRATION] '
labels: database, migration
assignees: ''
---

## Migration Summary

<!-- Brief description of the schema change -->

## Migration Type

- [ ] Add table(s)
- [ ] Modify table(s)
- [ ] Drop table(s)
- [ ] Add column(s)
- [ ] Modify column(s)
- [ ] Drop column(s)
- [ ] Add index(es)
- [ ] Add/modify RLS policies
- [ ] Add/modify functions
- [ ] Add/modify triggers
- [ ] Seed data

## Tables Affected

<!-- List all tables affected by this migration -->

-

## Schema Changes

```sql
-- Paste migration SQL here
```

## RLS Policy Changes

<!-- Describe any RLS policy additions or modifications -->

- [ ] No RLS changes
- [ ] New policies added
- [ ] Existing policies modified
- [ ] Policies removed

## Backward Compatibility

<!-- Can the app function during migration? -->

- [ ] Fully backward compatible
- [ ] Requires coordinated deploy (app + DB)
- [ ] Breaking change (requires downtime)

## Data Migration

<!-- Does existing data need to be transformed? -->

- [ ] No data migration needed
- [ ] Data backfill required
- [ ] Data transformation required

## Rollback Strategy

<!-- How to undo this migration if needed (forward-fix only) -->

```sql
-- Forward-fix migration SQL
```

## Testing Checklist

- [ ] Migration runs successfully on local
- [ ] Migration runs successfully on dev
- [ ] RLS policies tested
- [ ] Existing functionality verified
- [ ] DS-013 compliance tests pass (T-001 through T-018)

## DS-013 Impact

- [ ] No DS-013 impact
- [ ] Age tier storage affected
- [ ] Guardian relationships affected
- [ ] Profile visibility affected
- [ ] Contact permissions affected

## Deployment Notes

<!-- Any special instructions for deployment -->
