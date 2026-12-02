# MetaMask — Brand

One theme, two variants (consumer + Developer); this file covers both. Values come from the
`@metamask/design-tokens` package (pinned at 13.0.0) in
[MetaMask/metamask-design-system](https://github.com/MetaMask/metamask-design-system)
(`packages/design-tokens/src/css`), after the September 2026 brand-palette refresh
(PR #1496 "update brand accent colors", PR #1489 "replace Geist with Inter").

`tokens.json` is the pinned snapshot (brand colours, dark theme, type roles), imported from the
package with the kit's `tokens import`. The `design-tokens:begin … end` block of `style.css`
mirrors it; never edit that block by hand. Two curation rules are applied on top of the raw
import (they keep tokens.json matching STYLE.md's documented class names):

- **Type roles are curated**: the video theme ships the plain role names STYLE.md documents
  (`body-lg`, `body-md` + `-medium`/`-bold`, …) rather than the package's fuller set
  (`body-lg-regular`, `button-label-*`, `page-heading`, …).
- **Values are pre-scaled 1.75x** for the 1080p canvas, so tokens.json stores rendered px
  and `scale` stays 1 (font-weight and letter-spacing are never scaled).

To move to a new release:

```bash
npm pack @metamask/design-tokens@<version>
explainer tokens import --from metamask-design-tokens-<version>.tgz --name metamask --version <version> --out tokens.json
# then re-apply the two curation rules above by hand (see git history of tokens.json for the mapping)
explainer tokens build --theme <this theme dir>     # regenerate tailwind.css
# then copy any changed value into style.css's design-tokens block and update this file
```

The kit's `--check` fails if a text colour drops below 4.5:1 on a surface.

## Color

| Token | Value | Source token | Use |
|---|---|---|---|
| `--color-bg` | `#000000` | `background-default` (dark) | Canvas. OLED black, not charcoal. |
| `--color-surface` | `#18181b` | `background-section` | Cards, panels. |
| `--color-surface-2` | `#222226` | `background-subsection` | Nested rows, code blocks. |
| `--color-fg` | `#ffffff` | `text-default` | Headlines and body. |
| `--color-muted` | `#a3a4a7` | `text-alternative` | Secondary copy. |
| `--color-muted-dim` | `#949596` | `grey400` | Tertiary copy. Replaces `text-muted` (`#66676a`), which fails AA on dark surfaces. |
| `--color-border` | `#e2e2ff26` | `border-muted` | Card hairlines. |
| `--color-accent` / `--mm-orange` | `#fa4b00` | `orange400` (was `#ff5c16`) | The brand signal: key word, active item, glow. |
| `--mm-blue` | `#8b99ff` | `primary-default` | Interactive/primary things, links, "the flow". |
| `--mm-lime` | `#b9f302` | `success-default` | Success, "after", added lines. |
| `--mm-purple` | `#c66ef5` | `purple300` | Third category colour. |
| `--mm-red` | `#ff7584` | `error-default` | Removed lines, errors. Sparingly. |
| `--mm-yellow` | `#f0b034` | `warning-default` | Warnings. |

Rule of thumb: **one orange moment per scene**, blue for structure, lime for "good".
In the Developer variant the same picks are exposed as `--dev-orange`, `--dev-blue`,
`--dev-lime`, `--dev-purple`, `--dev-red`, and the canvas is `#0a0a0a` (the developer fox's
own black) with a faint dot grid — the only local, non-token values.

## Typography

- **Inter** for display and body: `--font-family-default` in `@metamask/design-tokens` 13.0.0. Sizes, weights, line heights and letter spacing are the design system's type roles (see STYLE.md), scaled 1.75x for the 1080p canvas.
- The tokens also define `--font-family-hero: 'Grotzec Cond'`. It is a commercially licensed face, so it is **not** bundled, loaded or referenced by this skill. Display stays on Inter.
- MetaMask's `MMSans` (accent) and `MMPoly` (hero) are the proprietary brand faces. They are not licensed for this repo, so they are *not* embedded. Two open PRs (#1499, #1581) are still deciding their replacement — revisit when one merges.
- **JetBrains Mono** for code and identifiers. Inferred: the tokens define no mono face.
- Inter and JetBrains Mono are the same latin-subset woff2 files for both variants, shipped in the kit release bundle's `fonts/` (OFL-licensed); the theme's `@font-face` loads them from there (`/fonts/*.woff2`) and the renderer serves them to Chrome from the local kit.

## Shape and surface

Rounded everywhere (consumer 12 / 20 / 28px, Developer 8 / 14 / 20px, pills for chips). Dark surfaces are stepped greys with a 1px cool-tinted hairline (`#e2e2ff` at 15%), echoing the app's elevation model. No hard corners, no blueprint grid.

## Logo and fox

`fox.ts` holds the **refreshed fox, unmodified**, from
[`metamask-mobile/app/images/fox.svg`](https://github.com/MetaMask/metamask-mobile/blob/main/app/images/fox.svg)
(palette `#FA4B00` / `#FF7A42` / `#CC3D00` / `#571A00` / `#F5F5F5`) as facets so they can be
animated (`foxMark`, `assembleFox`).

- The fox is a ConsenSys trademark and the source file is © ConsenSys. This is fine for MetaMask-internal and team videos; check with brand before using a video externally.
- Do not recolour, reshape, outline, or add effects to the mark itself. Glow goes *behind* it.
- `metamask.io/assets` still lists the pre-refresh palette (orange `#FF5C16`), so it is not the source for colours. The design-system tokens are.
- The official Lottie/Rive fox animations in `metamask-mobile/app/animations/` were not used: the Lottie files are 5-6 MB each and predate the refresh, and Rive needs a runtime. The built-in assemble animation uses the current artwork and renders deterministically.
- `wordmark.ts` inlines the official stacked "Meta / Mask" wordmark, unmodified, from the MetaMask logo pack linked on metamask.io/assets (`MetaMask/MetaMask-logo-white.svg`, single path) as `wordmark(height, fill)`. It is single-colour and palette-neutral: use it white on black; do not tint, outline, or animate it.
- **Not the rebrand wordmark.** The pack file is dated 2024. The Brand Migration Implementation Plan (Confluence, DS space, 2026-09-03) says the new wordmark is a separate asset the brand team is still iterating on (stacked vs horizontal undecided). This is the *current published* wordmark; swap it when the new one lands.
- The same pack's fox is the **pre-refresh** palette (`#FF5C16`, `#E34807`), so the fox comes from metamask-mobile instead. Only take the wordmark from the pack.

## MetaMask Developer assets

All unmodified, inlined from the same logo pack into `developer.ts` (`foxDeveloperMark`,
`developerWordmark`, `revealDeveloperFox`):

- `MetaMask Developer/MetaMask-icon-fox-developer.svg` — wireframe fox. Six paths: `#0A0A0A` body, `#FF5C16` orange ears, `#D075FF` purple cheeks (2 paths), `#89B0FF` blue chin, `#BAF24A` lime eyes + nose.
- `MetaMask Developer/MetaMask-logo-developer-white.svg` — horizontal lockup "MetaMask Developer", single colour, viewBox 801×162.

The pack's `with-margins` fox and black wordmark are not needed for dark video.

## Status and caveats (checked 2026-10-11)

- The pack files are dated 2024-2025, i.e. **before the 2026 refresh**. The developer fox's four colours are exactly the *old* brand values that design-system PR #1496 replaced (`#FF5C16` → `#FA4B00`, `#D075FF` → `#C66EF5`, `#BAF24A` → `#B9F302`, `#89B0FF` → `#73A6FF`). No refreshed Developer fox was found in `metamask-mobile`, `metamask-design-system`, or the MetaMask GitHub org. If brand ships one, replace the layers in `developer.ts`.
- The wordmark caveat above applies to the Developer lockup too: it is the *current published* one, not the rebrand's.
- UI colours and type roles come from `@metamask/design-tokens` 13.0.0 (see above), so the video chrome matches the product even where the fox artwork is older. Only the Developer canvas and dot grid are local.
- Trademark: the fox and wordmarks are ConsenSys / MetaMask marks. Fine for internal and team videos; check with brand before external use. Do not recolour, outline, restyle or animate the wordmark.
