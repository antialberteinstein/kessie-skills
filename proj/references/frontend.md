# UI, client and E2E

## Client architecture (for any framework)

| Layer | Contains | Doesn't contain |
|---|---|---|
| `domain/` | Data types, validation schemas, pure business rules (totals, sorting, filtering, expression parsing) | I/O, UI |
| `data/` | Repositories, the single adapter that calls the backend, app-wide state | Display logic |
| `services/` | Auth client, notifications, error mapping, platform integrations | Components |
| `ui/` | Screens, shared components, navigation | Direct backend calls |

Logic in `domain/` is pure, so it can be unit tested without UI or network.

## Rules from day one

1. **i18n and theming from the very first component.** All text goes through a translation function (e.g. `t("Vietnamese text", "English text")` or i18n keys). Colors come from theme tokens. Adding these later is very costly.
2. **A shared text component.** On native, text must be inside a Text component. Add a static test (AST scan) to block bare text if the framework requires it.
3. **Stable accessibility labels** (`accessibilityLabel`, `aria-label`, `Semantics`) double as E2E selectors (`getByRole(name)`). Don't use CSS or element-order selectors.
4. **Forms keep drafts:** navigating to a sub-page (create a category or related person), cancelling a dialog, or pressing Back with the keyboard open never loses what was typed. The save button is disabled while saving, so nothing is sent twice.
5. **Money input:** use a safe parser (no `eval`), integers in the smallest unit. Consider a custom keypad if arithmetic is needed. Dates use a bounded picker (e.g. no future dates).
6. **Errors:** show only messages mapped from codes. Error states come with an action (retry, sign out). Never show raw server messages.
7. **Order and totals come from the domain.** The UI doesn't sort or recompute on its own.
8. **Mobile-first:** test at a small phone viewport, no horizontal overflow. Compact cards, touch targets ≥ 44pt. The edit tap area is separate from switches and delete buttons.
9. **Navigation:** decide early (a library or hand-rolled), record an ADR. Don't add a navigation library or UI kit midway without asking the user.
10. **Performance:** long lists use virtualization, memoize filter and grouping results, avoid repeated computation in render.

## E2E with a simulated backend

- Intercept backend requests at the network layer (Playwright `page.route`, MSW, a mock HTTP client). Keep state in the test's memory so data survives a reload.
- **Never** add a login shortcut or "test mode" to the release bundle.
- Run at least two projects: desktop and mobile viewport (if there is a web build).
- Each test collects runtime errors (`pageerror`, `console.error`) and asserts there are none. Check for no horizontal overflow: `document.documentElement.scrollWidth <= innerWidth`.
- Minimum flows: create, edit, delete, cancel delete; reload keeps data and order; invalid input can't be saved; empty state; server errors show the mapped message.
- Have a script that takes light/dark screenshots on desktop and mobile for review. Look at the screenshots before reporting done.

Minimal Playwright config for an app with a web build:

```ts
projects: [
  { name: "desktop", use: { ...devices["Desktop Chrome"] } },
  { name: "mobile", use: { ...devices["iPhone 13"], defaultBrowserType: "chromium" } },
],
webServer: { command: "<web run command>", url: "http://127.0.0.1:<port>", reuseExistingServer: !process.env.CI },
```

## Limits of web and emulators

Web previews and emulators **can't** prove: the system keyboard, the hardware Back button, native date pickers, permissions (photos, notifications), secure storage, push. Changes touching these need "needs verification on a device" in the PR and an entry in the `/kessie-skills:proj ship` › qa checklist.

External skills: depending on the framework, e.g. `react-native-best-practices` (Callstack), `vercel-react-best-practices`, `expo-*` (Expo), `flutter-expert` (Jeffallan); general: `frontend-ui-engineering` (addyosmani), `webapp-testing` (Anthropic), `accessibility-compliance` (wshobson).
