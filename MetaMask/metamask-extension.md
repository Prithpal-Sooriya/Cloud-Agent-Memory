# Playbook: MetaMask/metamask-extension

Evolving playbook. Bullets have unique IDs for incremental updates without "context collapse".

## Strategies and Hard Rules (SHR)

- **[shr-001] Environment Setup**:
  - `nvm install && corepack enable && yarn install`, then pin Node to the **literal `.nvmrc` version** (not `nvm current`): `export PATH="$HOME/.nvm/versions/node/v<version>/bin:$PATH"; hash -r`
  - `nvm use` alone loses to `/exec-daemon/node` (Node 22)
  - `$(nvm current)` chained after `nvm install` returns the pre-install version
  - wrong pin fails `yarn install` with `"current Node version X does not satisfy the required version"`
  - pin BEFORE first install, verify `node --version`. Also `export COREPACK_ENABLE_DOWNLOAD_PROMPT=0` (`[ts-005]`)
  - decide with `ls -d node_modules`, not the log: `/tmp/cursor/async-install/install-user.log` `"Started from stale build ..., skipping install script"` means no repo has node_modules
  - `/tmp/cursor/` may be missing entirely (background setup never scheduled). Missing log ≠ install succeeded
  - run install in tmux (~1–3 min, redirect to file). Repo is fully readable without node_modules
- **[shr-002] Pre-push validation**:
  - `yarn lint:tsc > /tmp/tsc.log 2>&1`
  - changed files must have zero errors (`grep "error TS" /tmp/tsc.log | grep -c <your paths>` = 0)
  - errors only in untouched files that also show on `origin/main` = pre-existing. Note and push, don't fix in the PR (`[shr-003]`)
- **[shr-003] Dependency-upgrade scoping**: only `package.json` + `yarn.lock`. Verify other-file errors are directly caused before touching. Pre-existing issues stay out of the upgrade PR.
- **[shr-004] Cloud task instructions win**: Cloud Agent instructions requiring commit/push/tests override repo `AGENTS.md` "don't commit/stage by default".
- **[shr-005] Search for in-flight PRs before implementing an issue fix**:
  - popular issues often have a community PR open
  - `gh api -X GET search/issues -f q='repo:MetaMask/<repo> is:pr is:open in:title <fix keywords>'` + search the issue number itself (`q='repo:... <issue-number>'`)
  - call out any duplicate PR in the summary and PR body. Reviewer picks
  - unquoted `in:title` with the *fix* phrasing finds PRs keyword searches miss. `in:title ERC-1155 transfer amount` found the PR after three keyword searches found nothing
  - read the issue number off a matching PR's `Fixes #N` line instead of hunting the issue separately. Satisfies `[shr-002]` traceability in one call
- **[shr-006] Resume Bugbot triage from remote state**:
  - before switching branches/installing: query unresolved review threads with reply bodies + fetch remote heads
  - marked reply names a fix → verify: code on current head. Fix and parent heads are ancestors of stacked child heads. CI buckets agree
  - all agree → resolve the already-answered thread. No repeating/replying/committing/pushing

## Useful Code Snippets and Templates (CODE)

- **[code-001] Mocha `it.each` type fix**: prepend `@ts-expect-error` + annotate callback args explicitly (the suppression makes params implicit `any`, TS7031). Reference: `ui/components/app/alert-system/utils.test.ts`.

  ```typescript
  // @ts-expect-error This is missing from the Mocha type definitions
  it.each(cases)('handles $type', ({ type }: (typeof cases)[number]) => {
    // ...
  });
  ```
- **[code-002] Arc / Stable dual-identity gas tokens (USDC, USDT0)**:
  - on Arc (`0x13b2`/`eip155:5042`) native gas token IS USDC. Same balance also ERC-20 at `0x3600000000000000000000000000000000000000` (Stable: USDT0 at `0x779ded0c9e1022225f8e0630b35a9b54be713736`)
  - Accounts API returns both: native `eip155:5042/slip44:5042` @ 18 decimals, ERC-20 @ 6. Identical amounts, both priced. Never "unify" — deliberately opposite:
  - asset-list/send: keep **native**, hide ERC-20 via `ui/components/app/assets/enablement/networks-customization.ts`
  - swap/bridge: reverse. Hide **native** via `BRIDGE_ASSET_PICKER_HIDDEN_ASSETS` in `shared/constants/bridge.ts` (router validated for ERC-20 only)
  - under assets-unify-state the native row is *derived*, not stored: `getAccountTrackerControllerAccountsByChainId` (`shared/lib/selectors/assets-migration.ts`, mirrored in mobile at `app/selectors/assets/assets-migration.ts`) emits it only when `AssetsController.assetsInfo[assetId].type === 'native'`, seeded from `packages/assets-controller/src/defaults.ts`
  - any filter removing the ERC-20 must first confirm the native entry is present. Else token drops from list while `assetsBalance` still counts it (ASSETS-3900)
  - `useArcDefaultTokens` imports the ERC-20 id → manual import of `0x3600...` reports `"token already added"`
- **[code-003] Module-level in-flight request cache**:
  - reset the de-dup promise with `.finally()` on the *assigned* promise: `refreshPromise ??= doFetch().finally(() => { refreshPromise = undefined; })`. Never a `finally` inside an IIFE
  - a sync throw in the async prologue runs the inner `finally` before the assignment. Pins a settled promise → request never retries
  - cover with a "retries after failure" test. Reference: `shared/lib/token-api/supported-networks.ts`
- **[code-004] assets-unify-state hide invariant**:
  - hiding a token MUST set `assetPreferences[assetId].hidden` via `AssetsController.hideAsset` (dispatch `actions.hideAsset(toAssetId(address, chainId))`)
  - `removeCustomAsset` is NOT a hide: `allTokens` derives from `assetsBalance ∪ customAssets` but `allIgnoredTokens` only from `assetPreferences[*].hidden`, and `addCustomAsset` seeds a zero-balance `assetsBalance` entry. Dropped custom assets stay visible
  - `selectAllEvmAssets`/`selectAllMultichainAssets` skip only `allIgnoredTokens`/`allIgnoredAssets`
  - mirror `ui/pages/token-management/token-management.tsx`: dispatch `ignoreTokens`/`multichainIgnoreAssets` **and** `hideAsset` unconditionally
  - writes gated on compile-time `ASSETS_UNIFIED_STATE_ENABLED` (true in `builds.yml`); reads additionally on remote `assetsUnifyState`. Write-side bugs reproduce only for rollout users (reads as flakiness)
  - keep addresses checksummed end-to-end (`normalizeAssetId`, `toChecksumHexAddress`). Lowercasing silently breaks `includes()`

## Troubleshooting and Pitfalls (TS)

- **[ts-001] Memory-efficient testing**: RAM limits on `yarn jest <path>` → prepend `NODE_OPTIONS=--max-old-space-size=4096`. Full `yarn test` prone to timeouts.
- **[ts-002] Jest coverage overhead**: always `--coverage=false` on individual test runs.
- **[ts-003] Ticket attachments unreachable — reconstruct from public MetaMask APIs**:
  - Jira/Slack attachments undownloadable on Cursor Cloud VMs (Jira REST 403, MCP has no attachment tool, `FetchMcpResource` 404, Slack DM `channel_not_found`). Don't burn calls
  - pull the address from the ticket and query:
    - `https://accounts.api.cx.metamask.io/v5|v6/multiaccount/balances?accountIds=eip155:<chain>:<address>&networks=eip155:<chain>` (exact CAIP-19 ids, decimals, balances the client will persist)
    - `.../v2/accounts/<address>/balances?networks=<decimalChainId>`
    - `.../v1/supportedNetworks`
    - `https://price.api.cx.metamask.io/v3/spot-prices?assetIds=<caip19,...>&vsCurrency=usd`
  - stronger than a state dump: shows what the controller *will* receive
  - `$JIRA_INTEGRATION_PLAYBOOK_URL` may hold a local machine path. Probe `${VAR:0:30}`, skip if not fetchable
- **[ts-004] Use the Grep tool, not shell `rg`, when match text matters**:
  - shell `rg` can return matched substrings *replaced*. Searching `0x3600...|ARC_USDC|eip155:5042` returned lines where `ARC_USDC_ERC20_TOKEN_ADDRESS` had become `n_ERC20_TOKEN_ADDRESS` and every address / CAIP id had become a bare `n`
  - paths/line numbers stay correct. Fine for "which files mention this", never for reading identifiers/addresses/asset IDs
  - use the Grep tool (correct rendering, supports `-C` / `glob` / `type`). Fall back to reading the file
- **[ts-005] Corepack hydration before install**: keep no-prompt env + pinned Node. Fresh worktree with no node_modules state file → `corepack hydrate .yarn/yarn-corepack.tgz --activate` directly, then `yarn install --immutable`. Don't call `yarn yarn-binary:hydrate` first — Yarn may refuse workspace scripts pre-install.
- **[ts-006] `gh api search/issues`, not `gh issue list --search`, on cloud VMs**:
  - read-only cloud `gh` makes `gh issue list --search "..." --json number,title,url` exit 0 with placeholder rows (`[{"number":0,"title":"","url":""}]`). Silent
  - use `gh api -X GET search/issues -f q='repo:<owner>/<repo> is:issue <terms>' --jq '.items[] | "\(.number) | \(.state) | \(.title)"'`
  - search is fuzzy (quoted `in:title` often ignored)
  - no matches may mean Jira-only (webhook reports use `[url|url]` markup, often no GitHub issue). Describe the report in the PR body. Don't invent an issue number
- **[ts-007] `yarn lint:eslint <paths>` is not scoped — and needs the explicit flat config**:
  - script hardcodes `eslint .`. Paths append, not replace
  - cold-cache fresh VM: "3-file lint" ≈10 min wall, prints nothing until done. Looks like a hang; confirm with `ps -eo pid,etime,time,args | grep eslint` (growing `TIME` = working)
  - scoped lint: `yarn lint:changed:fix` (~1s) or `NODE_OPTIONS='--max-old-space-size=6144' npx eslint <paths> -c ./.eslintrc.js`
  - `.eslintrc.js` exports ESLint 9 flat config. Do NOT set `ESLINT_USE_FLAT_CONFIG=false` (circular-config error)
  - formatter-only output from `lint:changed:fix` can mean ESLint passed silently (it propagates ESLint's exit status)
  - `node_modules/.cache/eslint` cold-cache is what makes it ~10 min. Full-repo `yarn lint:eslint` in tmux = certainty before push
- **[ts-008] Extension dependency changes cascade into LavaMoat/e2e failures**:
  - any `yarn.lock` change can invalidate checked-in LavaMoat policies
  - symptom: all e2e-chrome/firefox jobs fail fast with `.controller-loaded` timeout while builds/unit tests pass
  - log line above the timeout is the real error (e.g. `Policy does not allow importing @metamask/assets-controllers from @metamask/assets-controller` — policy key `@metamask/assets-controller>@metamask/assets-controllers`)
  - always `yarn lint:lockfile:dedupe` (fix: `yarn dedupe`) + regenerate ALL policies `yarn lavamoat:auto` (~16GB RAM, ~20 min), commit regenerated `lavamoat/**/policy.json`
  - don't skip because an older bump's policy diff is on main: deduping two package copies renames the compartment and main's policy names the nested one
  - diagnose via `validate-lavamoat-policies` conclusions across runs. Never assume infra flake without checking sibling PRs' identical failures
- **[ts-009] Extension state-shape changes need e2e fixture updates**:
  - new controller state fields break:
    1. `test/e2e/tests/settings/state-logs.json` (key + wildcard descriptor, `"field": {"*": "string"}`)
    2. `test/e2e/tests/metrics/state-snapshots/errors-after-init-opt-in-ui-state.json` (`"field": "object"` masked entry, alphabetical)
  - background snapshots unaffected for `persist:false`
  - also add required fields to `selectAssetsControllerStateForBalances` (`ui/selectors/assets.ts`); `jsdoc/require-param` applies to JSDoc'd test helpers
- **[ts-010] Caret bumps float on a lockfile merge**:
  - after a `yarn.lock` conflict: branch locked a caret range below the newest release? Don't `yarn install` from main's lockfile alone. Yarn picks the highest match (`^20.0.2` → 20.1.0)
  - restore main's lockfile. `yarn install --mode=update-lockfile`. Pin each intended locator `yarn set resolution <pkg>@npm:<range> npm:<exact>` (one descriptor from the key, not comma-joined). Re-install
  - confirm `yarn install --immutable` + `yarn dedupe --check`
  - `yarn up -E` wrong tool: rewrites manifest exact, still floats transitives
- **[ts-015] `check-pr-max-lines` is advisory, not required**:
  - fails PRs over 1000 changed lines (no test exclusion; ignores lock/snap/lavamoat/agent-dirs); auto-applies size labels (XS<10 … XL)
  - NOT a required status check. Merged size-XL PRs routinely fail it
  - when it fails a large intentional PR: verify it's the ONLY failure, cite a merged precedent, document in PR. Don't panic-split
- **[ts-018] SonarCloud S9383 on fire-and-forget `trackEvent` → `.catch(() => undefined)`, never `void`**:
  - quality gate fails on unawaited promises from useAnalytics
  - repo pattern: `trackEvent(builder.build()).catch(() => undefined);` (precedent `ui/helpers/utils/network-management-metrics.ts`)
  - `void` is an eslint `no-void` error in `ui/` ('off' only in dev/webpack overrides)
  - mocks must match the real signature (`trackEvent(...)` returns `Promise<void>`): `const mockTrackEvent = jest.fn((_built: AnalyticsEvent) => Promise.resolve());` (import type from `shared/lib/analytics/create-event-builder` for `.mock.calls[0][0]` typing)
- **[ts-020] `mm anvil` seeding — custom mnemonic, HST mint quirk, ethers from node_modules**:
  - `mm` daemon runs anvil with fixed mnemonic `spread raise short crane omit tent fringe mandate neglect detail suspect cradle` (chain 1337, port in `.mm-server` → `subPorts.anvil`)
  - first derived account (`m/44'/60'/0'/0/0`) = extension wallet
  - default foundry keys unfunded. Deploying from `0xac09...` fails with misleading `ExecutionRevertedError: Out of gas: gas required exceeds allowance: 0` at estimateGas
  - deploy custom-symbol ERC20s with repo `ethers` v5 + `@metamask/test-dapp/dist/constants.json` `hstAbi`/`hstBytecode` (constructor `(initialAmount, name, decimals, symbol)`). No forge/solc
  - HST mints `initialAmount * 10^decimals` to deployer: `factory.deploy(100, 'Microsoft', 18, 'MSFT')` → exactly 100 MSFT
- **[ts-025] Extension live check in a fresh worktree**:
  - `yarn build:test`/`yarn start*` fail immediately `ENOENT ... development/.webpack/launch.js`. Run `yarn webpack:tsc` once, then `yarn start:test --no-watch` (~50s, LavaMoat off)
  - seed wallet without fixtures: `printf '<srp>\n<password>\n' | npx mm launch --context prod --self-onboarding --extension-path dist/chrome`
  - open asset: `mm navigate "chrome-extension://<id>/home.html#/asset/<caipChainId>/<urlencoded caipAssetId>"` (`<id>` from `mm get-state`)
  - `mm list-testids` returns `{items:[...]}`, not `testIds`. Wrong key prints `[]`, looks like no actions
  - comment-avoidance vs `jsdoc/check-param-names`: appending a positional param to a JSDoc'd function forces a new `@param`. Append a destructured trailing options object (`{ isRwa }: { isRwa: boolean }`) instead
