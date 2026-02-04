## What changed

<!-- Describe the changes in this PR -->

## Why

<!-- Explain the motivation for these changes -->

## Links

- Issue: #
- POA:
- Decision:

## Type of change

- [ ] Bug fix (non-breaking change that fixes an issue)
- [ ] New feature (non-breaking change that adds functionality)
- [ ] Breaking change (fix or feature that would cause existing functionality to not work as expected)
- [ ] Database migration
- [ ] Documentation update
- [ ] Refactor (no functional changes)

## Backward compatibility

<!-- Describe any backward compatibility implications -->

- [ ] No breaking changes
- [ ] Breaking changes documented above

## RLS implications

<!-- For database changes, describe RLS policy impacts -->

- [ ] No RLS changes
- [ ] RLS policies added/modified (see migration)
- [ ] RLS test coverage added

## DS-013 implications

<!-- For changes affecting minors/age verification -->

- [ ] No DS-013 impact
- [ ] Age verification affected
- [ ] Guardian system affected
- [ ] Cross-age contact affected
- [ ] Age-gated features affected

## Verification steps

<!-- How can reviewers verify this change works? -->

1.
2.
3.

## Rollback plan

<!-- All changes must be forward-fixable. Describe the recovery strategy. -->

- [ ] Can be reverted with a new PR
- [ ] Requires data migration for rollback
- [ ] No rollback needed (non-breaking)

## Checklist

- [ ] Links: Issue/POA + any Decision entry
- [ ] Env routing verified (banner shows expected env)
- [ ] DB changes only via migrations
- [ ] DS-013 checks pass (T-001 through T-018)
- [ ] Secrets not introduced without secrets_map update
- [ ] Self-review completed
- [ ] Tests added/updated
- [ ] Documentation updated (if applicable)
