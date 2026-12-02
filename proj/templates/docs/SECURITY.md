# Security notes — {{PROJECT_NAME}}

## Measures in place
- Authentication: TODO (provider, where the client stores tokens — keychain/secure storage, no localStorage for long-lived tokens).
- Authorization: TODO (RLS/rules/middleware). All user data is restricted by owner; cross-account references are blocked at the data layer.
- Input validation: TODO (schema in the client + constraints in the DB).
- Errors: only messages mapped from codes are shown; server payloads, tokens and credentials are never shown or logged.
- Secrets: only public variables in the client; secrets live on the server/vault/CI secrets.
- Logs: no personal or financial data is logged.

## Dependency audit
- Command: TODO (npm audit --omit=dev / pip-audit / cargo audit …). Last run: TODO, result: TODO.
- Known warnings and the reason for temporarily accepting them: TODO. Never use "fix --force" if it downgrades the framework.

## Operational limits
- TODO: what has NOT been audited/verified (e.g. rate limits, SMTP, production config).
