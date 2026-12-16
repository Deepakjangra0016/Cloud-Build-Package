# Integration boundary — proposed, not implemented

The prototype deliberately uses synthetic project definitions and a separate encrypted demo database. It does not activate actual REDCap projects or accept desktop passwords. The explicit staging check uses HTTPS POST with `content=project` and `content=metadata`; tokens are transient, redirects are disabled and no participant records are requested. The result is only a field/instrument count. Do not use production tokens.

## External Module contract (next integration spike)

These are logical operations, not actual REDCap endpoints. Choose the installed External Module framework's supported routing and authentication methods on staging before implementing them.

| Operation | Request | Response / checks |
|---|---|---|
| authorize | state, code challenge, device registration | authenticated browser flow, approved redirect, scoped one-time code |
| exchange | code, verifier | short-lived mobile session bound to user/device; rotating refresh |
| projects | session | only effective authorised projects |
| manifest | project ID, prior version | approved metadata version, supported features, rights, offline lease |
| changes | project ID, cursor | authorised delta, revisions, cursor; distinguish deleted vs inaccessible |
| commit | project ID, op UUID, local ID, event, instance, schema revision, baseline, patch | authorised per-op status; idempotency ledger; permanent ID mapping; conflict report |
| devices | session / admin rights | registered devices, revoke status, last sync |

Each server operation independently checks user, device, project, DAG, instrument, record, event, instance, operation, lock and metadata compatibility. Use supported REDCap methods only. Do not expose privileged tokens or direct SQL writes. Reject unknown fields, arbitrary API parameters and stale revisions. Live record upload remains a release gate.

## Required staged verification

1. Test desktop login/SSO with institution-approved redirect and session expiry.
2. Verify user effective rights and DAG for all endpoints, including negative cases.
3. Compare dynamic form behaviour to REDCap with a synthetic project: hidden values, required fields, blank/zero, date validation, checkbox, calculations, action tags, cross-event logic, repeats, locking, piping and multilingual forms.
4. Implement metadata version hashing, diff and migration; retain unsynced drafts and block incompatible changes.
5. Implement durable server operation ledger, identifier allocation and reconciliation. Never retry unknown commits with a new ID. Test crash after server write, network loss, revoked rights and concurrent edits.
6. Verify actual SQLCipher encryption, Android backup exclusion, OS key lifecycle, biometric/offline lease and security review. Test lost key recovery procedure without silently resetting database.
7. Add WorkManager network-constrained jobs and periodic metadata checks after real sync is enabled. OS execution is best-effort.

References: https://projectredcap.org/software/mobile-app/ ; https://github.com/vanderbilt-redcap/external-module-framework-docs ; installed REDCap API Playground (authoritative for this deployment).
