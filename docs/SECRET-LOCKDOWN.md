# Secret exposure auto-lockdown design

Design packet only, 28/12/2026. No secret values, no settings changed,
no live revocation performed or authorised by this document.

## Aim

A exposed secret should be contained in minutes by machinery, not wait
until Jonathan next has time to investigate. Human judgement is
reserved for decisions that are genuinely human: declaring a false
positive, accepting downtime from revocation, and closing the incident.

## Layers

### 1. Prevent the push

- GitHub secret scanning push protection on every repository, so a
  recognised secret is blocked before it lands.
- A local pre-receive equivalent in the estate tooling: Blocksmith
  checker plus secret-pattern scan on staged changes, failing closed
  with the file and line named, never echoing the value.
- Short-lived, narrowly scoped credentials by default, so an exposure
  has a small blast radius and a natural expiry.

### 2. Detect instantly

- Secret-scanning alerts, provider validity checks, and audit-log
  events feed one incident queue. Squabbler classifies the resulting
  CI/CD failures so a lockdown freeze is labelled as a security hold,
  not mistaken for ordinary red checks.
- Detection records provider, credential type, repository, commit,
  first-seen time, and validity state. The secret value itself is
  never copied into tickets, logs, chat, or receipts.

### 3. Contain automatically

On a confirmed-valid exposure, without waiting for a human:

1. **Revoke or rotate** through the provider API where a safe,
   idempotent route exists and the credential is estate-owned.
2. **Freeze** merges and releases in affected repositories; cancel or
   hold publish workflows. Freezing is reversible and therefore safe
   to automate.
3. **Quarantine artifacts** built after the exposure window: mark
   them untrusted, block promotion, and rebuild from clean inputs
   after rotation.
4. **Search** the estate for the same credential fingerprint, other
   copies in history, forks, artifacts, and logs, recording locations
   without values.
5. **Receipt** every step in a deed: trigger, times, actions taken,
   provider responses by status code, repositories frozen, artifacts
   quarantined, and what remains for a human.

### 4. Human approval boundaries

Automate containment; do not automate judgement.

- **Automatic:** push blocking, alerting, freeze, quarantine, search,
  receipt, and revocation of estate-owned credentials with a tested
  provider route.
- **Human approval first:** revoking a credential whose loss would
  break a live service with no replacement ready; deleting history or
  force-pushing; closing an alert as false positive; unfreezing;
  notifying external parties; any credential belonging to Joshua or
  a third party.
- **Never:** printing, committing, or transmitting the secret value;
  dismissing alerts to improve counts; weakening scanning to go green.

### 5. Recovery

1. Issue replacement credential with least scope.
2. Update consumers through the vault route, never chat.
3. Rebuild quarantined artifacts; verify provenance.
4. Unfreeze repository by repository as checks go green.
5. Close with an incident receipt: exposure window, containment time,
   rotation time, residual risk, and the preventive change made.

## Squabbler integration

Squabbler is the general CI/CD failure triage layer. For lockdown it
must distinguish at least: security freeze, secret-scan failure,
invalid lock pin, ordinary test failure, and infrastructure failure.
Each class gets a different route: freeze waits for incident closure,
lock pins go to Blocksmith auto-bumping, ordinary failures go to the
repair queue. A security hold must never be auto-merged around, and
its red state must be reported as containment working, not as drift.

## Speed targets

- Push protection: before landing.
- Alert to freeze: minutes, automated.
- Alert to revocation: minutes where a tested provider route exists;
  otherwise immediate packet to Jonathan with the exact credential
  type and provider, no value.
- Secret scanning cost is controlled the Blocksmith way: cheap local
  scan first, grouped estate scans, and no full-history rescan unless
  an incident requires it.
