# Security (baseline and PR review)

## Baseline (set up in phase 3, recorded in `docs/SECURITY.md`)

| Area | Requirement |
|---|---|
| Secrets | The client has only public variables (URL, publishable key, project ID). Service role, admin key, cron secret live on the server, in a vault or as CI secrets. `.env*` and credential files are gitignored. `.env.example` contains only placeholders |
| Session tokens | Native: keychain/keystore (secure storage). Web: avoid localStorage for long-lived tokens. Auto-refresh, and signing out clears everything |
| Authorization | At the data layer or server, with cross-access tests (`/kessie-skills:proj build` › backend). Least-privilege functions |
| Input | Schemas in the client and constraints in the DB. Parsers never use `eval`/`Function`. Never render user-entered HTML |
| Errors and logs | Map known error codes (regex whitelist); never show or log server payloads, tokens, email addresses, amounts. Only a safe "support code" |
| File storage | Private buckets, paths by user ID, short-lived signed URLs, MIME and size limits |
| Timeouts and retries | Set per scope (e.g. only for auth); never apply globally in a way that breaks uploads or legitimately slow writes |
| CI | `permissions: contents: read` by default, `persist-credentials: false`, secrets only in the jobs or environments that need them, never run secrets on PRs from forks |

## Security review checklist for a PR

- [ ] The diff contains no secrets: `git diff origin/main... | grep -inE 'secret|password|private_key|service_role|api[_-]?key|token'` (look at each hit; there may be false positives).
- [ ] New tables, collections or endpoints have authorization and cross-access tests.
- [ ] No new public variable carries a secret value.
- [ ] New error messages don't leak internal details; new logs contain no personal data.
- [ ] New platform permissions (camera, location…) have a reason and a permission description.
- [ ] New dependencies: still maintained, suitable license, no serious warnings.

## Honest security notes

`docs/SECURITY.md` records what **has** been done, what has **not** been audited (rate limits, SMTP, production config), and audit results with dates. Never claim "security audited" when only automated tools have been run.

External skills: `security-review`, `gha-security-review`, `find-bugs` (getsentry); the trailofbits audit set; `security-and-hardening` (addyosmani); `secure-code-guardian` (Jeffallan); plugins `security-guidance`, `security-scanning` (wshobson); `expo-upgrade`/`upgrading-react-native` when upgrading a mobile framework.
