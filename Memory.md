# Memory: Evolving Playbook (ACE Framework)

Evolving playbook accumulating strategies for all projects.

- **ACE Workflow**: every task through **Generator** (execute), **Reflector** (analyze), **Curator** (propose memory updates).
- **Immediate Retrieval**: identify repo → **immediately fetch** its memory file, no permission-asking.
- **Preserve Detail**: don't summarize/compress existing rules; itemized bullets.
- **Mandatory session close**: one of:
  - `UPDATE_NEEDED` — memory-update issue link(s), one per insight (Multi-Update Rule below).
  - `CLEAN_RUN` — one sentence on what made the run frictionless, after honestly completing the Reflector checklist.
- **Multi-Update Rule**: multiple insights (snippet AND troubleshooting tip) → separate issues per insight.

## Global Playbook (Strategies & Hard Rules)

### Strategies & Hard Rules (SHR)

- **[shr-001] Commit Author Identity**: all commits get `--author="Prithpal Sooriya <prithpal.sooriya@gmail.com>"`. Verify on amend.
- **[shr-002] Traceability**: PRs include the Jira ticket and GitHub issue link.
- **[shr-003] Minimal Scoping**: modifications scoped and minimal. Avoid regression.
- **[shr-004] Validation**: unit tests pass before requesting a memory update.
- **[shr-005] Memory-repo gh writes need the write-issues PAT**:
  - cloud VM default `gh` is read-only. `gh issue create`/`gh label create` on Prithpal-Sooriya/Cloud-Agent-Memory 403
  - prefix `GH_TOKEN="$CLOUD_AGENT_WRITE_ISSUES_PAT"`
- **[shr-006] Read Agent-Setup / playbook links first**:
  - trigger: Jira description has Agent-Setup block, `engineering-agent-playbook.md` link, or `JIRA_INTEGRATION_PLAYBOOK_URL`
  - fetch and follow before coding
  - covers: board transitions (IN PROGRESS → IN REVIEW → DONE), PR-link Jira comment, epic/human-only rules
- **[shr-007] Commit and push finished work unless told not to**:
  - existing branch/PR → commit + push each finished change same turn
  - never leave it only in the working tree. never wait for "please commit"
  - overrides generic commit-only-when-asked rules. all repos
  - hold only when user says so
- **[shr-008] PR screenshots/visual evidence go in a table**:
  - header cell = the check (what the shot proves). next row = image. 2–3 columns
  - before/after → two columns or two tables
  - checklist-with-shots → check/expected/image rows
  - video/Loom → link above the table
  - no stacked full-width images with caption paragraphs. Example:

  | A. Social tab keeps the bottom bar | B. Back from profile returns to the tab bar |
  | --- | --- |
  | ![A](https://github.com/user-attachments/assets/…) | ![B](https://github.com/user-attachments/assets/…) |

- **[shr-009] PR descriptions are terse**:
  - repo PR template → keep it. Fill each section minimally. Drop sections that don't apply
  - no template → Summary ≤3 bullets (≤10 words each) + verification checklist ≤5 rows
  - zero prose paragraphs. bullet fragments only
  - never restate the diff. no rationale essays
  - reviewer reads title + description. extra paragraphs are a tax

### Troubleshooting and Pitfalls (TS)

- **[ts-001] Explicit Node 24 PATH on cloud VMs**:
  - after `nvm install/use 24`: `PATH="$HOME/.nvm/versions/node/$(nvm current)/bin:$PATH"; hash -r`
  - `nvm use` alone can leave `/exec-daemon/node` (Node 22) winning `which node`
- **[ts-002] PAT-prefix every `gh issue list` on this repo**:
  - read-only default token makes `gh issue list --search` return placeholder `{number:0}` rows
  - `gh issue list --label` / unfiltered `--state open` return real `[]`, exit 0
  - both look like "no issues". not 403
  - always `GH_TOKEN="$CLOUD_AGENT_WRITE_ISSUES_PAT" gh issue list ...`

## Repository Specifics

Fetch and follow the itemized strategies for each domain:

- **MetaMask/core:** [https://raw.githubusercontent.com/Prithpal-Sooriya/Cloud-Agent-Memory/main/MetaMask/metamask-core.md](https://raw.githubusercontent.com/Prithpal-Sooriya/Cloud-Agent-Memory/main/MetaMask/metamask-core.md)
- **MetaMask/metamask-extension:** [https://raw.githubusercontent.com/Prithpal-Sooriya/Cloud-Agent-Memory/main/MetaMask/metamask-extension.md](https://raw.githubusercontent.com/Prithpal-Sooriya/Cloud-Agent-Memory/main/MetaMask/metamask-extension.md)
- **MetaMask/metamask-mobile:** [https://raw.githubusercontent.com/Prithpal-Sooriya/Cloud-Agent-Memory/main/MetaMask/metamask-mobile.md](https://raw.githubusercontent.com/Prithpal-Sooriya/Cloud-Agent-Memory/main/MetaMask/metamask-mobile.md)

---

## Agentic Memory Update Process (Reflect & Curate)

### 1. Reflection (Reflector)

Open-ended introspection ("did it go well?") produces false-positive `CLEAN_RUN` verdicts. Not acceptable.
Answer each with **concrete evidence from the session trace**. A true "none" must name what was checked.

1. **Backtracks**: every abandoned approach — tool call + pivot trigger.
2. **Stuck windows**: ≥3 consecutive calls debugging one problem. What unblocked it? Could a playbook rule have shortcut it?
3. **Errors absorbed**: every non-zero exit / failed test / lint failure / tool error. Preventable with new/existing rule?
4. **Playbook rules applied**: each rule ID actually relied on — intended outcome? Misled → flag for superseding UPDATE.
5. **Verdict**: exactly one of `UPDATE_NEEDED` (→ Curation) or `CLEAN_RUN` (one sentence; user will challenge no-ops).

**Mid-session checkpoint**: ≥5 calls on the same error → jot a one-line reflection candidate before continuing.

### 2. Curate a Delta Update (Curator)

- **ADD**: new insight → placeholder `[shr-NEW]`/`[code-NEW]`/`[ts-NEW]`. Real ID assigned on apply (avoids ID collisions across parallel runs).
- **UPDATE**: refine/supersede an existing rule. Reference its ID.
- **No DELETE**: obsolete/wrong → UPDATE with corrected version (preserves negative-knowledge signal).

### 3. Create the Memory Update Issue

Prefer `gh` CLI (one-shot labels, no URL encoding):

````bash
gh issue create \
  --repo Prithpal-Sooriya/Cloud-Agent-Memory \
  --title "Memory Update: [UPDATE] Refine memory limits" \
  --label memory-update \
  --label metamask-extension \
  --body-file - <<'EOF'
## Memory Delta Update Request

**Repository:** MetaMask/metamask-extension
**Operation:** UPDATE
**Section:** TS
**Target ID:** ts-001

### Reasoning
Previous limit in [ts-001] caused a stack overflow on the CI runner
during the integration suite. Bumping to 8192 resolved it.

### Proposed Entry (Copy-Paste Ready)
```markdown
- **[ts-001] Memory-Efficient Testing**: Prepend NODE_OPTIONS=--max-old-space-size=8192 to prevent CI timeouts on integration runs.
```

### Evidence
- Failing run: https://github.com/.../actions/runs/123
- Fix commit: <sha>
EOF
````

Labels: `memory-update` always + one repo label (`metamask-core`/`metamask-extension`/`metamask-mobile`).

**Flow B — web UI** (humans, or agents without shell): form defined in `.github/ISSUE_TEMPLATE/memory-update.yml`. The URL must carry the repo label:

```
https://github.com/Prithpal-Sooriya/Cloud-Agent-Memory/issues/new?template=memory-update.yml&labels=memory-update,<repo-label>
```

Optional prefill via query params matching each field's `id` (URL-encode values; `/` → `%2F`, spaces → `+`):

- `title=Memory+Update%3A+%5BUPDATE%5D+Refine+memory+limits`
- `repository=MetaMask%2Fmetamask-extension`
- `operation=UPDATE`
- `section=TS+%E2%80%94+Troubleshooting+and+Pitfalls` (must match the dropdown option text exactly)
- `target_id=ts-001`
- `reasoning=...` / `proposed_entry=...` / `evidence=...`

Fully-prefilled URL is long but valid. Reviewer confirms and clicks Submit.

**Body schema** (mirrored in `.github/ISSUE_TEMPLATE/memory-update.md`):
Repository / Operation (ADD|UPDATE) / Section (SHR|CODE|TS) / Target ID (existing ID or `NEW`),
then `### Reasoning` (root cause from session trace), `### Proposed Entry (Copy-Paste Ready)` fenced markdown, `### Evidence` (links).

### 4. Grow-and-Refine Note

Always share the issue URL with the user.
Curation runs unattended via the `update-memory` skill (`skills/update-memory/SKILL.md`). One draft PR per playbook.
Curation = assign real IDs to `[*-NEW]` placeholders, replace old bullet on UPDATEs, decide survivors.
User's gate = reviewing/merging that PR. Not approving each delta.
