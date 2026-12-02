# Stack selection matrix and reference stacks

## Scoring matrix (1–5, multiplied by weight)

| Criterion | Weight | Option A | Option B | Option C |
|---|---:|---:|---:|---:|
| Fits the target platforms | 3 | | | |
| Strong, testable data authorization | 3 | | | |
| Cost at the expected scale (free tier?) | 2 | | | |
| The user's existing skills | 2 | | | |
| Vendor lock-in / ability to leave | 2 | | | |
| Local testing tools (isolated DB, emulator) | 2 | | | |
| Ecosystem and docs, skills available for the agent | 1 | | | |
| **Total** | | | | |

Scores only support the discussion. The final decision goes in the ADR, with the reasoning in words.

## Reference stacks for personal apps (not fixed recommendations)

| Stack | Fits when | Data authorization | Notes |
|---|---|---|---|
| React Native/Expo + Supabase (Postgres, RLS, Storage, Edge Functions) | Cross-platform mobile, relational data, you want SQL and isolated DB tests | RLS `owner = auth.uid()`, composite FK `(owner_id, ref_id)` blocks cross-account references | Remote push needs a dev build; decide early how migrations are applied |
| Flutter + Firebase (Auth, Firestore, Functions, FCM) | Mobile, document-style data, push and offline needed out of the box | Security Rules on `request.auth.uid`, tested with the emulator | Limited aggregate queries; Functions need the Blaze plan |
| Next.js/Remix + Postgres (Neon/Supabase) + ORM | Web first, with server actions | Middleware + RLS or an owner check in every query | Logic lives on the server; API tests instead of RLS tests |
| Native (SwiftUI/Kotlin) + CloudKit/Room | One platform, deep native experience needed | Managed by the platform | Two codebases if a second platform is needed later |
| Custom backend (FastAPI/NestJS/Go) + Postgres | Lots of server logic, third-party integrations, payments | Authz middleware + DB constraints + API tests | You handle deploy, monitoring and infrastructure security yourself |

## Quick check before accepting

- [ ] Is there exactly **one** identity source?
- [ ] Is all user data authorized at the data layer or server (not only in the client)?
- [ ] Is there a way to run authorization tests **locally, in isolation** (DB container, emulator)?
- [ ] What are the public variables, and where do the secrets live?
- [ ] Does the app still run if optional services (push, analytics) aren't configured?
- [ ] What is the cost at 10× the expected number of users?
