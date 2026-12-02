# Applying DESIGN.md per stack

DESIGN.md has YAML frontmatter: `colors` (name → hex), `typography` (name → fontFamily, fontSize, fontWeight, lineHeight, letterSpacing), `rounded`, `spacing`, `components` (name → properties referencing tokens like `"{colors.primary}"`). The body describes Overview, Colors, Typography, Layout, Elevation, Components, Responsive and Do's/Don'ts. Read both: the frontmatter is the numbers, the body is the usage rules.

## Token mapping

| Stack | Token file (single source) | Usage |
|---|---|---|
| Web + CSS | `src/styles/tokens.css`: `:root { --color-primary: …; --radius-md: …; --space-4: … }` and `[data-theme="dark"] { … }` or `@media (prefers-color-scheme: dark)` | Components use `var(--color-primary)` |
| Tailwind v4 | `@theme { --color-primary: …; --radius-md: …; --font-sans: … }` in the main CSS | Classes `bg-primary`, `rounded-md` generated from tokens |
| Tailwind v3 | `tailwind.config` → `theme.extend.colors/borderRadius/spacing/fontFamily` read from a token module | As above |
| React Native / Expo | `src/ui/theme.ts`: `export const light = {…}; export const dark = {…}` + a hook (`useTheme()`) | `StyleSheet` takes colors from the hook; no hardcoded hex in screens |
| Flutter | `lib/theme/tokens.dart` → `ColorScheme`, `TextTheme`, `ThemeData(useMaterial3: true)` for light and dark | `Theme.of(context).colorScheme.primary` |
| SwiftUI | Asset catalog Color Set (Any/Dark) + `extension Color` + `Font` helpers | `Color.brandPrimary` |
| Jetpack Compose | `ui/theme/Color.kt`, `Type.kt`, `Shape.kt` → `MaterialTheme(colorScheme, typography, shapes)` | `MaterialTheme.colorScheme.primary` |

Naming convention: keep DESIGN.md's token names (`primary`, `ink`, `canvas`, `body-md`, `rounded.lg`) so they are easy to cross-check. Tokens like `{colors.x}` in `components` resolve to the matching variable.

## Application checklist

- [ ] One token file; no hardcoded hex or sizes in components (grep `#[0-9a-fA-F]{6}` outside the token file).
- [ ] Light and dark themes (dark approved by the user if it was derived).
- [ ] Fonts: valid license, with fallbacks, rendering Vietnamese diacritics correctly (if the UI is in Vietnamese).
- [ ] Contrast meets WCAG AA (`contrast.mjs`). Focus states are visible.
- [ ] Touch targets ≥ 44pt on mobile; DESIGN.md's responsive rules are applied.
- [ ] A style guide page shows colors, type, buttons, inputs, cards in both themes.
- [ ] Before/after screenshots (light/dark, mobile/desktop) attached to the PR.
- [ ] No logo, name, illustrations or proprietary fonts of the original brand.
