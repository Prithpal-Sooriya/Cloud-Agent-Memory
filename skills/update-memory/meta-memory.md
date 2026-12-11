# Meta-memory — curation lessons

Memory about the memory. Each entry is a pattern the curator (Prithpal) has repeatedly accepted or rejected on past `memory: curate …` PRs. Audit reads this file before judging proposals ([audit.md](audit.md) §2.6 `low-value`); [learn.md](learn.md) keeps it current.

Ground truth is the **reviewer's verdict on a curation PR**, not the issue's close state — issues closed by hand (e.g. after #270) show `COMPLETED` even though nothing merged. Rank signals:

1. Inline review comment on a curation PR: `skip`, `remove`, `too specific`, `too scoped` → negative.
2. Issue closed `NOT_PLANNED` → negative.
3. Issue in the Applied section of a **merged** curation PR whose bullet survived to `main` → positive.
4. Reviewer question ("global rule?", "convert to a skill?") → routing hint, not a verdict.

## Ledger

```
last_reviewed_pr: 494
last_reviewed_at: 2026-12-11
```

[learn.md](learn.md) only scans curation PRs and issue closures newer than this marker, then bumps it.

## Reject patterns (`OPT_OUT (low-value: <meta-id>)`)

- [meta-001] **Agent-harness guard workarounds.** Recipes for getting past a sandbox's git/commit guard: pi-harness guard, GPG signing, git-plumbing commits, GitHub-API commits, `--author` blocks, `--`-prefixed session dirs. Harness-specific, churns weekly, owner handles it out-of-band ("Remove GPG stuff, I'll try to figure something out here").
  - Evidence: #147, #157, #156, #171, #182, #204, #247; PR #151 (pi-guard bullets removed), PR #201 (`ts-006` removed).
- [meta-002] **Local machine / workspace repair.** Fixing one dev box or a fresh agent workspace: broken corepack shim, Homebrew Node path vs nvm, cloning `node_modules` from a sibling workspace when the disk is full, install-first bootstrap for a new workspace.
  - Evidence: #146, #174, #190, #218.
- [meta-003] **Agent-tooling mechanics.** How to drive Kandev/MCP/agent tools (reporting args, dead sessions, card moves, reading memory without MCP, recovering prompt attachments from the Kandev DB). Belongs in the tool's own docs or a skill, not a repo playbook.
  - Evidence: #144, #158, #216, #344, #345; PR #382 ("lets remove." on the fm-adverse exit-3 SHR bullets); #412 (PR #420, removed on review — EditPullRequestLabels is GitHub-MCP mechanics, not mobile knowledge); #582 (PR #611 review pass 2026-12-11 — Appium failing-spec extraction is check-runs scraping mechanics).
- [meta-004] **Too specific / one-off facts.** Internals of one function, one library version, or one incident that the next agent is unlikely to hit: `tldts` 7.x internals, `executeAssetsPipeline` swallowing errors, native-asset zero-address fallback, preview-only state fields of one release, a single crash's build vintage. Test: would this help a *different* task in the same repo next month? If not, reject.
  - Evidence: #143, #152, #197, #217, #239; PR #200 and PR #201 ("Remove, too specific." ×17); PR #269 ("Please remove, too scoped." on `code-002`, #232); #277 (PR #317, "remove this, we'll only add this back if this is raised again."); #300 (PR #315, "You can remove this, we've moved to vitest!"); #343, #372, #373 (PR #382, "too specific, remove" / "Bit too specific, remove" / "Not a fan of this, remove"); #390 (PR #420, "too specific, we can remove" — PriceChart PanResponder); #429 (PR #438, "remove to specific, maybe we should update meta-memory" — the 5-step TabView migration toolkit); PR #492/#493/#494 review pass 2026-11-20 (22 bullets removed as "too narrow" / "remove": single-test flush/waitUntilStable placement, one-off mm-CLI & agent-session recipes, route-registry & privacy-snapshot chores — "if I see this again we can think about it"). PR #609/#610/#611 review pass 2026-12-11 (28 of 41 applied bullets removed, most with a bare "remove": one package's Jest-stub internals #501, one library's remount recipe #521, one endpoint's security-verdict internals #511, one error message #527, one generated file's provenance #542, one file's QA quirk #604/#605, one feature's A/B-flag internals #510, one release-tag audit #593). Calibration: when the audit's evidence is a single incident or a single file's internals, default to opting out — the curator kept only cross-task process rules and pre-existing CI gates from those PRs.
- [meta-005] **Fork-based workflows.** Pushing via forks, fork remotes, SSH transport for fork workflow-file pushes. Owner direction: "remove, we will not use forks now". Fork-avoidance guidance itself is also rejected — the workflow has no fork step to document.
  - Evidence: #145, #219, #220; PR #269; #606 (PR #610 review pass 2026-12-11 — "remove" ×2 on the same-repo-heads SHR bullet).
- [meta-006] **Restating what a linter/formatter already enforces.** Lists of lint violations to fix, import-style rules the linter flags. The tool is the source of truth; memory adds nothing.
  - Evidence: #188, #196; PR #269 ("Thoughts on combining this with any existing lint rules?"); #408 (PR #420 — initially kept as a scope-surprise exception, removed on review anyway).
- [meta-007] **Known flakes and generic shell/tooling hygiene.** "Rerun, don't bisect" for a flaky shard; `$?` after a pipe; generic gh/git flag semantics. Not repo knowledge. Stacked-PR slicing/verification and CI-polling recipes belong here too — the curator rejects them as "not really specific to <repo>".
  - Evidence: #164, #173; #384, #385 (PR #420, removed on review — "too tool-generic for the playbook": gh api GraphQL `-F` flag semantics, merge-base PR slicing); PR #610/#611 review pass 2026-12-11 (#514 "not really specific to extension" — JSON check polling by bucket; #515/#531/#532 stacked-slice verify and conflict-side imports; #524 completed-job-log fetch; #570 red-check-vs-missing-files; #603 `gh issue view --comments` exit-0 quirk; #566 flaky CV shards — "a bad practice that i dont want to reinforce").
- [meta-008] **Routine merge/test chores.** "Update the `.snap`, don't fight it", deep-equal check after a hand-resolved locale merge, mock-vs-wrap for one hook in one suite.
  - Evidence: #208, #250, #251; PR #271 (`skip` on `ts-019`…`ts-023`); PR #494 review pass 2026-11-20 ("remove" on describeForPlatforms cache-reset and jest.mock-factory/no-use-before-define bullets, #477/#484); PR #611 review pass 2026-12-11 (#498 Platform.OS mock/restore override, #530 promise-returning mocks for fire-and-forget).

## Accept patterns (lean `APPLY`)

- [meta-101] **Gates the repo enforces in CI or review.** Pre-push checks, required changelog entries, format/lint commands that agents keep missing.
  - Evidence: #149, #150 — PR #151 kept only these (`shr-002` `format:check` gate, `shr-006` `CHANGELOG.md` pre-push gate) after every TS add was removed.
- [meta-102] **Process rules that change agent behaviour across tasks.** Scope discipline, verifying remote state before push, vacuous-verification traps, reading playbooks in full, shared mutable state across concurrent sessions.
  - Evidence: #237, #238, #241 (PR #269); #252, #254 (PR #271).

## Routing hints (do not opt out; add a `_judgement:_` note in the PR body)

- [meta-201] **Repo-agnostic guidance in a repo playbook.** If the rule would hold for any repo, note "candidate for global `Memory.md`" on the row. The reviewer asked this on PR #269 and PR #271; on PR #382 it was a directive ("Make this a global update, not just for mobile") and #355 was applied as `shr-008` in `Memory.md`.
- [meta-202] **Multi-step procedural recipes.** If the bullet is a recipe with more than ~4 steps, or it belongs to an existing skill (e.g. walkthrough videos → `explain-video`), note "candidate for a skill". The reviewer asked this on PR #201 and PR #271; PR #315 applied the 6-step messenger-action recipe (#298, `shr-007`) as an UPDATE with this note. On PR #420 it became a directive: "maybe react-compiler should be a PR on metamask/skills? look through your changes and remove them and instead add to a metamask/skills PR." — #394, #399, #400, #413 were rehomed to the react-compiler-migration skill (MetaMask/skills#246, merged 2026-11-12) and #423 was ported by close-out on the same direction ("compiler knowledge lives in the skills repo"). Reaffirmed on PR #438: "Are these all related to react-compiler? If yes, then maybe we can update the react-compiler metamask-skill?" (on the compiler CODE adds) and "maybe should be added to the react-compiler migration skill in metamask skills under assets." (on the marker-scan TS add).

## Entry format

```
- [meta-NNN] **<pattern name>.** <one-paragraph rule, including the test the auditor applies>.
  - Evidence: #<issue>, …; PR #<pr> (<quoted reviewer verdict>).
```

IDs: reject `meta-001…099`, accept `meta-101…199`, routing `meta-201…299`. Next ID = max in band + 1. Same ACE rule as the playbooks: never delete; UPDATE an entry when the curator's taste shifts and cite the PR that shifted it.
