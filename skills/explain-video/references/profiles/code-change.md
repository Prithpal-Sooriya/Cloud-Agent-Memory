# Profile: code-change

For a pull request, branch, commit range, or a piece of code the user wants explained. This is the original behaviour of the skill, unchanged.

## Signals

A PR URL or number, `gh pr` output, a branch or diff, a path in a repo, "walk me through this change". Default audience: engineers reviewing or onboarding. Ask for the audience if it is someone else (e.g. a PM or leadership wanting the gist: use Overview and no code).

## Ingest

- Run `gh pr view <n> --json title,body,commits,files` and `gh pr diff <n>`.
- Filter out noisy and generated files: lockfiles (`package-lock.json`, `pnpm-lock.yaml`, `bun.lock`), changelogs, snapshots, API reports (`**/api-report.md`, `**/*.api.json`), generated reference docs, and anything marked `DO NOT EDIT`.
- Note the problem, approach, and key mechanisms. Ask only about what the PR cannot tell you, such as the audience or exact business facts.
- Facts: file paths, function names, version numbers, and anything quoted from the PR body come from the diff or description. Follow [../facts.md](../facts.md); for most code walkthroughs the ledger is short or empty (numbers that are not facts — animation constants, sizes — go in its `allow` list).

## Importance triage

Rank every changed file and diff hunk into one of three categories:

| Category | Criteria | Presentation |
| --- | --- | --- |
| **Covered** | Changes that alter runtime behaviour, control flow, data shape, a public API, error handling, concurrency, or security. | Featured in dedicated scenes with a diagram or code snippet. |
| **Mentioned** | Renames, import/export changes, formatting, mechanical refactors, test updates, boilerplate, and config churn. | Collapsed into one spoken line (e.g. *"The rest of the PR covers test updates and re-exports"*). No dedicated scene. |
| **Skipped** | Generated files (`api-report.md`, `*.api.json`), lockfiles, changelogs, snapshots, generated reference docs, and anything marked `DO NOT EDIT`. | Omitted entirely from visual scenes and spoken narration. |

**Grouping rule:** when changes across multiple files are many and similar (for example, adding the same error parameter across six API handlers), group them into one scene instead of one scene per file.

**Narrative ordering:** order scenes to build understanding, not by git commit or alphabetical file order. For example, introduce and define a new type or interface before showing the functions where it is used.

## Depth

Default inferred from PR size. Scene count and length follow depth, not a fixed count.

- **Overview:** diagrams only, no code, ~60–90 seconds, 3–5 scenes. For a high-level picture.
- **Standard (default):** diagrams plus 2–4 short code snippets, ~2–3 minutes.
- **Deep dive:** annotated diffs, ~4–5 minutes, 8–10 scenes. Only when asked.

## Scenes and code rules

Diagrams and code snippets only, no paragraphs on screen. Anchored visuals: show a real hunk only when the narration is about that code. Max 10 lines per snippet and about 4 snippets in Standard; trim the hunk to the relevant lines and highlight changed lines. Overview shows no code. The narration explains why and what, names the file and function, and never reads code aloud. Captions use the one Whisper pass from verify-audio; caption text is the line's `display` spelling (`onAfterChange`, not "on after change").

## Defaults

Script style: Natural. Theme: Motion Engineering, or MetaMask Developer for MetaMask repos and engineer audiences, or MetaMask when the video is for a wider internal audience.

## Plan contents (shown at approval, in addition to the shared items)

- **Triage table:** Covered (scene number, file, function, snippet excerpt), Mentioned in one line, Skipped (files omitted and why).
- **On-screen snippets:** exact code hunks and source files.
- **Scene list:** one idea per scene.

## Verify after render

Every file or function named in the narration matches the diff. Run `./kit/bin/explainer facts scenes.json --facts facts.json --also segments/*/index.ts` if the ledger is non-empty.
