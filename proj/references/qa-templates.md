# QA templates

## 1. Test plan by AC

| AC | Layer | Test (file › name) | Needs a device/real environment? |
|---|---|---|---|
| AC-01 | E2E | e2e/<module>.spec › "…" | No |
| AC-04 | Isolated DB | db-tests/<suite> | No |
| AC-06 | Device | checklist §… | **Yes** |

## 2. Evidence report

```markdown
### Verification of <feature/issue> — YYYY-MM-DD
| AC | Evidence | Result |
|----|----------|--------|
| AC-01 | e2e … (desktop + mobile) | Pass |
| AC-04 | Isolated DB: suite … | Pass (isolated) |
| AC-06 | — | Unverified: needs a device |

Commands: typecheck/lint/format pass · unit <n>/<n> (lines <..>%, branches <..>%) · e2e <m>/<m> · DB <suites> · build pass.
Unverified: <…>. Coverage counts only the measured files and doesn't represent the whole app.
```

## 3. Real device / environment checklist

**Device/browser** ___ · **OS** ___ · **Build** vX.Y.Z (release artifact) ___ · **Date** ___ · **Network** ___

### Install and session
- [ ] The app opens on its own (dev server off); icon and name are correct.
- [ ] Sign up, confirm, sign in; on a weak network an error appears in reasonable time, no hang.
- [ ] Fully closing and reopening keeps the session; signing out clears it.
- [ ] Switching accounts leaves no data from the previous account.

### Each module (from the "needs a device" AC)
- [ ] Input: correct keyboard type, never two keyboards at once, bounded date picker.
- [ ] Back: with the keyboard open, only hides the keyboard; no draft is lost.
- [ ] Create, edit, delete; reopening the app shows the correct data and order.

### Permissions and integrations
- [ ] Permissions (photos, notifications, location) are requested at the right time; if denied, the app still works.
- [ ] Notifications or push arrive (record the delay); the fallback works when config is missing.
- [ ] Light/dark theme and language have no leftover untranslated text.

### Conclusion
Pass / Fail · Issues found · Redacted screenshots
