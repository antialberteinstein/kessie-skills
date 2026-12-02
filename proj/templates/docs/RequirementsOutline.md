# {{PROJECT_NAME}} — Requirements Outline

> Status: Draft | Approved YYYY-MM-DD. Source of truth for product behavior; the agent proposes, the user approves. When another document (prompt, module breakdown, issue) conflicts, this file wins. Last updated: {{DATE}}.

## 1. Goals and scope
- Users: TODO. Problem: TODO. Platforms: TODO. Project type: TODO.
- In scope for v1: TODO (3–6 modules).
- Out of scope for v1: TODO.

## 2. Navigation and UI (drop if there is no UI; for a CLI: list of commands and flags; for an API/library: see the API contract)
- Main navigation structure: TODO (e.g. bottom bar: A · B · (+) · C · Settings).
- Principles: mobile-first, no horizontal overflow, light/dark, language: TODO.

## 3. Module: TODO
### 3.1. Listing and lookup
### 3.2. Add/edit/delete
### 3.3. Valid data (currency unit, dates, limits)
### 3.4. Statistics / aggregates
<!-- Detailed flows and acceptance criteria: docs/modules/<Module>.md -->

## 4. Account, settings, notifications
- Sign-in: TODO. Session persistence: TODO. Settings: TODO. Reminders: TODO.

## 5. Data and permissions
- Each record belongs to one user; the backend denies cross-account access.
- Soft or hard delete: TODO. Sample data for new accounts: TODO (yes/no).

## 6. Quality and acceptance
- Unit/integration for business logic; E2E for the main flows; checks on a real device/environment before release.
- Each module is accepted against the AC table in docs/modules/.

## 7. Current limitations
- TODO (offline, realtime, multi-currency…). Items here are roadmap candidates.

## Decision history

| Date | Decision | Reason | Impact (AC, existing data) |
|---|---|---|---|
| {{DATE}} | Spec created | — | — |
