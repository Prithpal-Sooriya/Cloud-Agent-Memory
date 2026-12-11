# Playbook: MetaMask/metamask-core

Evolving playbook. Bullets have unique IDs for incremental updates without "context collapse".

## Strategies and Hard Rules (SHR)

- **[shr-001] Environment Setup**: `nvm use && yarn install` in root.
- **[shr-002] Project Type**: monorepo, many packages.
- **[shr-003] Type Checking**: root `yarn build` (`tsc --build tsconfig.build.json`). Resolves TS project references in dependency order.
  - package-level `yarn build:clean` fails TS6305 ("Output file .../dist/index.d.ts has not been built") when workspace deps lack `dist/`
  - triggers: fresh clone, after `build:only-clean`
  - run root build first
- **[shr-004] Changelog Requirements**: update the related package's changelog per PR, with correct PR link. Changelog users are package consumers.
- **[shr-005] Changelog Exceptions**: ESLint/lint-cleanup PRs (return types, renames, lint fixes, no behavior change) → no changelog entry.
- **[shr-006] Review-comment resolution requires code push**:
  - implement + push in the same turn, with commit hash and push confirmation
  - not just drafted reply text
  - wording-only request → state explicitly no code changes
- **[shr-007] Cross-controller methods = messenger actions, never constructor callbacks**:
  - controller A needing B's method must NOT get a callback/option in A's constructor. Reviewers reject. Breaking change.
  - steps:
    1. `const MESSENGER_EXPOSED_METHODS = ['<method>'] as const` beside module constants.
    2. `this.messenger.registerMethodActionHandlers(this, MESSENGER_EXPOSED_METHODS)` in B's constructor.
    3. Regenerate `packages/<pkg>/src/<Controller>-method-action-types.ts` via the package's `messenger-action-types:generate` script (`yarn messenger-action-types:generate`). Never hand-edit. Method JSDoc is copied verbatim into it ([shr-008]).
    4. Add `<Controller>MethodActions` to the `<Controller>Actions` union.
    5. Export only specific `<Controller><Method>Action` types from `index.ts`, not the `*MethodActions` union.
    6. In A: add action type to `AllowedActions`, call `this.messenger.call('<Controller>:<method>', ...)`, register/forward in the test harness.
- **[shr-008] Terse JSDoc/comments only**:
  - 1–2 line summary + only needed `@param`/`@returns`/`@throws`
  - no essays/rationale/inline examples. That belongs in PR description or README
  - method JSDoc is copied verbatim into generated files (e.g. `*-method-action-types.ts`). Verbosity is amplified

## Useful Code Snippets and Templates (CODE)

- **[code-001] Integration-test house style — follow the skill**:
  - new `*.integration.test.ts` (assets-controller fast-lane/pipelines especially) → load `skills/integration-test-house-style/SKILL.md` in this repo
  - raw: https://raw.githubusercontent.com/Prithpal-Sooriya/Cloud-Agent-Memory/main/skills/integration-test-house-style/SKILL.md
  - covers: 8-step template (header docblock after imports, response-surface tables, `describe.each` rows, one `run<Thing>` helper, tiny named helpers, `toStrictEqual`, shared fixtures, numeric-range comments) + oxlint/jest/jsdoc gotchas
  - exemplar: `packages/assets-controller/src/pipeline/buildFastFetchSources.bsc-spam-token-filtering.integration.test.ts`

## Troubleshooting and Pitfalls (TS)

- **[ts-001] Lint cleanup = Oxlint, not ESLint (migrated away)**:
  - format with **oxfmt** (`yarn lint:misc`), not Prettier. No `eslint` script anymore
  - `yarn prettier --check` passes files `lint:misc:check` rejects (oxfmt also sorts imports)
  - sequence:
    1. `yarn oxlint <files> [--fix]` (repo-wide `yarn lint:oxlint [--fix --prune-suppressions]`)
    2. `yarn lint:misc --write <files>`, verify `yarn lint:misc:check` (CI `Lint (lint:misc:check)` job)
- **[ts-002] Changelog CI + `no-changelog` label**:
  - "Check changelog" fails on package changes without `CHANGELOG.md` update. Unless PR has `no-changelog` label
  - behavior-free changes (docs/comments/README/lint) → skip entry, `gh pr edit <num> --repo MetaMask/core --add-label no-changelog`
  - real changes: entry under `## [Unreleased]` with `([#XXXX](https://github.com/MetaMask/core/pull/XXXX))`
- **[ts-003] Private members use hash syntax** (`#memberName`), not TS `private memberName`. Lint flags `private readonly` as violations.
- **[ts-004] superstruct v3.4+ StructError message format**:
  - failing `define`/`definePattern` struct (e.g. `CaipAssetTypeStruct`) throws `` Expected a value of type `StructName`, but received: `value` ``
  - not classic superstruct's "Expected a StructName, but received ..."
  - nested failures are prefixed with the dotted path `At path: importedAssets.1 -- Expected a value of type ...`
  - write jest `toThrow` regexes accordingly (e.g. `/At path: importedAssets\.1 -- Expected a value of type .../`)
- **[ts-005] Restore `oxlint-suppressions.json` after `oxlint --fix`**:
  - `yarn oxlint <files> --fix` rewrites it even with zero fixes. Drops the trailing newline → `lint:misc:check` fails
  - after any `--fix`: `git restore oxlint-suppressions.json` (no real changes) or include in `yarn lint:misc --write oxlint-suppressions.json`
- **[ts-007] Open same-repo PRs against MetaMask/core — fork PRs structurally fail CI**:
  - "Check changelog" and "Validate changelog diffs" resolve `origin/<head-ref>` inside MetaMask/core. ANY fork-sourced PR fails them, regardless of content
  - github-tools `check-changelog@v1` checks out `repo: github.repository` + `ref: github.head_ref`
  - `check-merge-queue-changelogs` runs `git merge-base origin/<base> origin/<pr-branch>` → `fatal: Not a valid object name origin/<branch>`
  - write access confirmed (`gh api repos/MetaMask/core/collaborators/Prithpal-Sooriya/permission` → `write`; origin is SSH)
  - preferred: `git push origin <branch>` → `gh pr create --repo MetaMask/core --base main --head <branch>`
  - existing fork PR:
    1. prove changelog locally (`node .github/actions/check-merge-queue-changelogs/check-changelog-diff.cjs <base-changelog> <pr-changelog> <merged-changelog>`, exit 0 = content fine)
    2. close fork PR with an explanatory comment, open same-repo PR. Update changelog links to the new PR number
    3. delete the redundant fork branch (`git push git@github.com:Prithpal-Sooriya/core.git --delete <branch>`)
- **[ts-008] core PR review conventions + transient-state concurrency pattern (PR #10230 round 1)**:
  1. Minimal PRs. No explanatory doc comments on new state fields/helpers (lint doesn't require JSDoc).
  2. Changelog entries ONE sentence, no export enumeration.
  3. After public-method JSDoc changes, re-run `yarn workspace <pkg> run messenger-action-types:generate`. Verify zero diff vs main if reviewer wants no generated-file churn.
  4. Prefer simple value unions (`'loading' | 'loaded'`) over rich encodings unless asked.
  5. Transient UX state on mutex-serialized fetches: set marker at EVENT time BEFORE `await mutex.acquire()`. Settle in an OUTER `finally` wrapping the whole mutex section. Never only inside the post-mutex fetch (Bugbot: "Queued switch omits loading status").
  6. Thread hygiene: reply `gh api repos/MetaMask/core/pulls/<n>/comments --input -` with `{"body":..., "in_reply_to":<commentId>}`. Resolve via GraphQL `resolveReviewThread(input:{threadId:"PRRT_..."})`. Re-requesting review from the author's own account 422s — human re-approves.
- **[ts-009] Repetitive tests as `it.each` tables**:
  - same body across methods/inputs/statuses → `const testCases = [...] as const` + `it.each(testCases)('...', ...)` from the start, split per scenario
  - house patterns: `it.each([401, 500])('throws ... %s')`, `$prop` interpolation, `describe.each` for mirrored describes
  - `as const` rows keep `service[method]` type-safe (spread readonly with `[...ids]`); arrow rows need explicit return types (`explicit-function-return-type`)
- **[ts-014] Kandev: `@metamaskbot <command>` comments are bot triggers, not review feedback**:
  - classify non-actionable: no file changes, no commit, no push, no local verification
  - same for branch moves from human merging main (pure-main 213-file diffs). Verify by diffing last known head vs new tip. All main's → do nothing
  - serve repeat rounds with a single state-check pair (`pr view` failing/pending/mergeable/review + GraphQL unresolved-thread count). No re-audits for identical snapshots
  - `report_pr_auto_fix_outcome_kandev` often absent → state classification (non_actionable/action_taken/blocked) in reply text
  - pending-only rounds also non-actionable. publish-previews rounds show a COMPLETE green snapshot → no polling at all
- **[ts-017] Post-#9651 (main) pipeline wiring**:
  - `getAssetsState` moved from `executeAssetsPipeline` ctx param into constructors of `TokenDataSource`, `PriceDataSource`, `DetectionMiddleware`, `CustomAssetGraduationMiddleware` (all require it)
  - `AssetsControllerStateInternal` → `AssetsControllerState` (types.ts)
  - import `Caip19AssetId` from `../types.js`, not `@metamask/utils`
  - fix old test wiring: add `getAssetsState: () => state` to constructions, drop from `executeAssetsPipeline` calls
  - triage: API records zero batches ⇒ constructor option undefined (middleware errors swallowed). oxlint "error typed value" on fixture ⇒ grep type imports vs current `types.js`
- **[ts-020] Extending an options-object parameter in TS tests = 3-site edit**:
  - destructure line, type annotation, harness helper's JSDoc `@param options.<name>`
  - run the single test file immediately. Babel-jest parses <10s, catches all three
  - `oldText` ending at `}>` → check the following `{` before replacing
- **[ts-022] Comment bar for NEW code is stricter than precedent density**:
  - JSDoc = one-line summary + only the tags oxlint requires (`@param options.x` members when the object is documented, `@returns`). No rationale/history paragraphs (→ PR description)
  - inline `//` only when the title/constant name doesn't carry the fact. "The captured USDC price is pegged around one dollar" keepable. Restating the `it(...)` title or the flag name is slop
  - constant one-liners: subject only
  - before push: grep diff for `//` and JSDoc length. Every block >4 lines must be tags, not prose
- **[ts-027] REST 403 "rate limit exceeded" (even though `gh api rate_limit` shows quota remaining — secondary rate limiting) → pivot endpoints instead of retrying**:
  - GraphQL: `gh pr view <num> --json statusCheckRollup` or `gh api graphql -f query=...`. Runs on a separate quota, returns per-check `detailsUrl`
  - job logs: `gh api repos/{owner}/{repo}/actions/jobs/<job-id>/logs`, `<job-id>` parsed from the `statusCheckRollup` detailsUrl (`.../actions/runs/<run>/job/<job-id>`)
  - avoid `gh run list` and `commits/<sha>/check-runs` REST endpoints on repeat
- **[ts-028] core PR CI checks out `refs/pull/N/merge`, not the PR head**:
  - jobs run the merge into LATEST main. Main moving mid-session silently changes what CI executes
  - failure referencing absent code → `git fetch origin refs/pull/<N>/merge`, inspect `FETCH_HEAD` tree, merge new main locally, reconcile (snapshot rule)
  - keep merging until `refs/pull/N/merge` ≡ branch
- **[ts-030] New `packages/*/jest.config.*.cjs` needs 3 lint steps**:
  1. add glob to jest-config group in root `oxlint.config.ts`
  2. `yarn oxlint --suppress-all` (`import/unambiguous` entries — glob does NOT disable the rule)
  3. `yarn lint:misc --write oxlint-suppressions.json` (`--suppress-all` strips trailing newline, oxlint variant of [ts-005])
- **[ts-031] Broken local watchman silently yields empty jest lists**:
  - `yarn jest --listTests` → 0 files, exit 0 ⇒ suspect Homebrew watchman (`libfmt.11.dylib` missing)
  - use `--no-watchman` or `brew reinstall fmt watchman`
  - never read empty list as "no tests exist"
- **[ts-032] New required controller-state fields break state literals repo-wide — diagnose via `yarn lint:tsc:check`** (`tsc --build tsconfig.lint.json`, typechecks TESTS unlike `yarn build`):
  - hits fixtures, data-source tests, middlewares, migrations, selectors — files the PR never touched
  - fix literals (add fields, `{}` for maps)
  - bump `tsc-suppressions.json` counts only for idioms main already suppresses there
  - beware incremental reprinting + truncated output: enumerate from the FULL log (`grep '^  packages/' | sort | uniq`), not a head window
- **[ts-034] Remote branch may move between turns; fetch before push**:
  - user can merge main / push via GitHub UI between turns
  - before amending/pushing: `git fetch origin <branch>` and compare `git log --oneline -1 origin/<branch>` vs local
  - `git push --force-with-lease` rejected with "stale info" → do NOT force. Rebase onto `origin/<branch>`, then push a plain fast-forward. `git checkout --theirs` for AA conflicts where your replayed commit is a strict refinement
  - rebase may change tests/source → re-run and re-measure coverage thresholds calibrated on the old base. Re-amend
- **[ts-035] Vacuous verification: grep over missing input looks like success**:
  - verifying "X is absent"? First prove the INPUT exists
  - `ls dir | grep -c x` and `grep x file || echo 0` print "0" when dir/file don't exist
  - guard with `test -f <file> && ...`, `set -o pipefail`, or loud producer errors (check stderr, not just stdout count)
  - "Absence ✓" without proven-present input = unverified
- **[ts-036] PR body/title and /tmp staging files are shared mutable state — verify before trust**:
  - maintainer or concurrent session can overwrite your PR body (seen: #10230's body replaced)
  - can clobber generic /tmp staging paths (seen: `/tmp/pr-body.md` flipped to another PR's body mid-turn between commands)
  - after interference signals (push rejected): re-fetch title AND body, grep-verify identity before editing
  - `gh pr edit --body-file` only after a `&&`-chained grep-assert on the staging file
  - use unique /tmp filenames (`pr-body-restore-10230.md`), re-verify before use
  - PR bodies have no git history. Recovery = reconstruct from knowledge + CHANGELOG + title (GraphQL: `pullRequest(number:)`, not `issue(number:)`)
- **[ts-038] Watching for a `@metamask-previews` build from a core PR**:
  - preview version = released version + `-preview-<9-char PR branch head sha>`
  - publishes lag push (CI first, plan 30+ min). Old previews unpublished while local node_modules keep working
  - snapshot the FULL version list dynamically at watcher start (hand-copied snapshots miss `0.0.0-preview-*` → false positives)
  - new version = this PR's build only if sha suffix matches a seen branch head
  - REST 403 → poll `git ls-remote` (branch head) + `npm view <pkg> versions --json`
- **[ts-039] Release merge can park a changelog bullet inside the released version**:
  - after `git merge origin/main`: main may have moved `## [Unreleased]` into `## [x.y.z]`. A clean auto-merge can leave the PR-only bullet there
  - → `Validate changelog diffs` fails with `missing from the "Unreleased" section after merge`
  - move it back under `## [Unreleased]`
  - check: `node .github/actions/check-merge-queue-changelogs/check-changelog-diff.cjs <origin/main changelog> <working changelog> <working changelog>`
- **[ts-040] Override tests must not reuse the current default**: override value must differ from what the code already hardcodes. Else the test passes before the option is read. Sentinel like `custom-ohlcv.v2`. Confirm the test fails, then implement.
- **[ts-041] Jira browse URLs are not the issue body**:
  - unauthenticated `https://<site>.atlassian.net/browse/KEY-123` returns the SPA shell (JS bundle mentioning `bifrostMultiFallback`), not the description. Don't search it
  - use authenticated `/rest/api/3/issue/KEY-123` or stop and say the ticket couldn't be read
  - confirm a fetch is real text before following links inside it
