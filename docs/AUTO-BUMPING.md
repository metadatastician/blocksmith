# Blocksmith auto-bumping plan

Added at Jonathan's direction, 28/12/2026.

## Principle

Do not wait for a calendar. When the canonical registry, a reusable
workflow, or an approved upstream action changes, derive the new lock
immediately, group every affected repository by identical lock delta,
and open one bump pull request per group. Dependabot remains useful
for external dependency discovery; Blocksmith owns internal pins,
reusable-workflow transitive pins, permissions, and trope roles, which
Dependabot cannot judge.

## Event-driven flow

1. **Trigger** — registry merge, reusable-workflow merge, approved
   upstream release, or manual dispatch. No polling loop.
2. **Derive** — ATS2 kernel resolves the transitive graph, exact SHAs,
   permission subsets, and trope roles. Poisoned derivation produces
   no lock and a named verdict, never a partial bump.
3. **Group** — repositories with the same lock delta share one
   prepared change description and evidence packet; each repository
   still gets its own branch and pull request because checks and
   rulesets are per-repository.
4. **Cheap gate first** — local re-derivation, lock diff, permission
   widening check, and workflow syntax check run before any expensive
   estate workflow. A failed cheap gate opens no pull request.
5. **Open grouped bumps** — capped batches, sequential within an
   organisation, respecting GitHub rate limits. Stop on 429 or a
   secondary-limit denial; never work around either.
6. **Verify and merge** — clean-through only: live re-verification,
   exact check denominator, zero failures, no unresolved threads, no
   requested reviewers. Anything else is packeted, not forced.
7. **Receipt** — deed records trigger, registry hash, old and new
   lock hashes, grouped repositories, pull requests, check
   denominators, merges, and packeted remainder.

## Actions-cost awareness

Auto-bumping costs Actions minutes: every bump pull request runs CI.
The plan therefore budgets explicitly.

- Batch by identical delta; do not open one pull request per pin.
- Only repositories whose derived lock actually changes are touched.
- Cheap local derivation and syntax checks precede CI.
- A canary repository runs first for a new registry generation; the
  estate batch follows only if the canary is green.
- Concurrency caps per organisation; superseded bump branches are
  closed rather than left running stale checks.
- Scheduled reconciliation is a backstop only, at low frequency, to
  catch missed events. It is not the primary mechanism.
- Each batch receipt records estimated and actual Actions minutes so
  cost is visible against failures prevented.

The saving is against the present cost: repeated failed runs from
stale or invalid pins, secret-scan jobs dying before scanning, and
manual fixing repository by repository.

## Boundaries

- No hand-editing generated locks.
- No permission widening inside a bump; widening is a separate,
  human-approved change.
- No trope change inside a bump; a secret-scan action becoming a
  publisher is a design change, not a version bump.
- No bypass, red merge, test weakening, or gate-label application.
- Joshua review requests remain suspended until 16/01/2027 under
  Jonathan's ruling; packet instead.
