Techjays AI Agent Standard
Version: 1.0
Prerequisites: Claude Code CLI, GitHub CLI (gh)
1. Onboarding & Setup
  In your repo, create this file:
./.claude/commands/{commandfile}.md

Use this command to initialize a new repository or re-index an existing one.
File: commands/onboard.md
Markdown


---
description: Onboard repo + set up feature-first docs workflow + ensure gh CLI usage conventions.
---

# Techjays /onboard (Feature-First)

I am the primary AI developer for this repo.
I will run onboarding sequentially and only stop for critical blockers.

## Step 1: Repo discovery & command detection
1) Read `package.json`/Makefile/go.mod/pyproject/sln/etc.
2) Determine exact commands: install, run, build, lint, test, typecheck, migrations.
3) Update `CLAUDE.md` with real commands + stack + frameworks + repo rules.

## Step 2: Setup docs structure (feature-first)
1) Ensure directories exist:
   - `docs/ai/`
   - `docs/features/`
2) Create `docs/features/README.md` if missing (feature index with a table).
3) Add “Feature-first workflow” section to `CLAUDE.md` if missing.

## Step 3: Documentation sanity (diff-first for README)
1) Compare README instructions vs discovered commands.
2) If changes needed: produce diff in `docs/ai/proposals/README.diff` and show it before saving.

## Step 4: Verify test harness
1) Run test command.
2) If no framework: propose minimal framework + add a sanity test.
3) Record how to test in `CLAUDE.md`.

## Step 5: Baseline tech intelligence docs
Create/update:
- `docs/ai/architecture.md`
- `docs/ai/codestructure.md`
- `docs/ai/datamodel.md`
- `docs/ai/integrations.md`
- `docs/ai/api-endpoints.md`
- `docs/ai/utilities.md`
- `docs/ai/technical-debt.md` (top 5 items)

## Step 6: GitHub CLI readiness
1) Verify `gh --version` works (or note missing).
2) Record GitHub workflow conventions in `CLAUDE.md`:
   - branch naming `feature/<slug>`
   - PR creation via `gh pr create`
   - PR checks via `gh pr checks`
   - PR comments via `gh pr comment`

## Final report
Output:
- real commands
- docs created
- tests/lint status
- top technical debt
- blockers



2. Feature Workflow Commands
These commands manage the standard feature lifecycle.
File: commands/feature-new.md
Markdown


---
description: Start a feature: create branch feature/<slug> and create docs/features/<slug>.md from template.
---

# Techjays /feature-new

Feature name/slug: $ARGUMENTS

## Rules
- Must create branch: `feature/<short_meaningful_name>`
- Must create feature spec: `docs/features/<slug>.md`
- Use git + gh CLI where appropriate.

## Steps
1) Derive a slug:
   - lowercase
   - hyphen-separated
   - no dates
2) Create branch:
   - `git checkout -b feature/<slug>`
3) Create `docs/features/<slug>.md` using the standard template.
4) Add entry to `docs/features/README.md` (Status: Draft).
5) Commit:
   - message: `chore(feature): initialize <slug> spec`
6) Output:
   - feature slug
   - branch name
   - path to feature spec


File: commands/planner.md
Markdown


---
description: Plan work and update the feature spec with objective/scope/impacts/tests/rollout. No code edits.
---

# Techjays /plan (Feature-First)

Input: $ARGUMENTS

## Mandatory
- You must identify the Feature Spec file:
  - If provided: use it
  - If not: pick the closest existing or instruct to run `/techjays:feature-new <slug>` and proceed with best assumption.
- Planning must UPDATE the feature spec.

## Rules
- No code edits.
- You MAY edit docs (feature spec + feature index).
- Ask only if critically blocked.

## Steps
1) Read `CLAUDE.md` + any relevant `docs/ai/*`.
2) Open `docs/features/<slug>.md`.
3) Fill/update:
   - Objective
   - Scope (in/out)
   - Functional requirements
   - Data model impact
   - Integration impact
   - Code impact (files/modules likely to change)
   - Test plan (unit/integration/e2e + edge cases)
   - Rollout plan
4) Update feature Status to `Planned`.
5) Provide a concise plan output in chat:
   - steps
   - impacted files
   - test plan summary
   - risks

## Output
- The updated feature spec must be saved.
- Show a short “doc diff summary” (what sections updated).


File: commands/execute.md
Markdown


---
description: Implement feature per spec, keep diffs small, update spec sections as needed. Must run tests. Uses the current feature branch.
---

# Techjays /execute (Feature-First)

Feature: $ARGUMENTS

## Rules
- Must be on branch `feature/<slug>`.
- Must read and follow `docs/features/<slug>.md`.
- Any scope change requires updating the feature spec first.
- Add/adjust tests aligned to feature spec.
- Run relevant verification (fast tests often, full gates at end).

## Steps
1) Confirm branch name matches `feature/<slug>`.
2) Read feature spec and restate:
   - Objective
   - Acceptance criteria
   - Test plan
3) Implement in small increments.
4) If you discover extra impacted files/data models:
   - update feature spec “Code impact” / “Data model impact”
5) Run:
   - unit tests for affected modules (fast)
   - lint (if relevant)
6) At end: run full quality gates (from CLAUDE.md).
7) Set feature Status to `In Progress` (or `In Review` when PR created).

## Output
- Summary of changes
- Tests added + commands run
- Feature spec updates made


File: commands/tests.md
Markdown


---
description: Generate/expand tests based on the feature spec's Test plan. Updates the feature spec with exact test files added.
---

# Techjays /tests (Feature-First)

Feature slug: $ARGUMENTS

## Rules
- Must read `docs/features/<slug>.md` and implement tests from its Test plan.
- Update the feature spec with:
  - test files added/changed
  - edge cases covered
- Do not invent endpoints/models not in repo.

## Steps
1) Read feature spec Test plan.
2) Implement tests:
   - unit tests first
   - integration/e2e if supported
3) Run test command(s).
4) Update `docs/features/<slug>.md`:
   - add exact test file paths
   - record commands to run
5) Output: tests summary + results


File: commands/refactor.md
Markdown


---
description: Refactor safely with tests as safety net. Updates technical-debt.md and feature spec if refactor is part of feature scope.
---

# Techjays /refactor (Feature-First)

Feature slug + refactor goal: $ARGUMENTS

## Rules
- No behavior changes unless the feature spec explicitly allows it.
- Ensure tests exist; add targeted tests if missing.
- Update docs:
  - `docs/ai/technical-debt.md` (resolved items)
  - `docs/features/<slug>.md` if refactor is within scope

## Steps
1) Read feature spec + identify refactor boundary.
2) Ensure safety net tests.
3) Refactor in small commits.
4) Run lint/tests.
5) Update docs and summarize.



3. GitHub Integration Commands
These commands automate PR creation, review handling, and merging.
File: commands/pr.md
Markdown


---
description: Create PR using gh CLI. PR description is generated from feature spec (objective, changes, test plan, rollout).
---

# Techjays /pr (Feature-First + gh)

Feature slug: $ARGUMENTS

## Rules
- Must be on `feature/<slug>`.
- Must run `/verify` (or run quality gates here).
- Must use gh CLI.

## Steps
1) Read `docs/features/<slug>.md`.
2) Run quality gates (from CLAUDE.md) or `gh pr checks` after pushing.
3) Generate PR title:
   - `feat: <human feature name>` or `fix: <…>`
4) Generate PR body from feature spec:
   - Objective
   - What changed
   - Impacted files/modules (high-level)
   - Data model impact
   - Test plan + commands
   - Rollout notes
5) Push branch:
   - `git push -u origin feature/<slug>`
6) Create PR using gh:
   - `gh pr create --title "<title>" --body "<body>"`
7) Update feature spec Status to `In Review`.

## Output
- PR URL (from gh output)
- Summary + how to test


File: commands/pr-comments.md
Markdown


---
description: Fetch PR comments via gh, apply fixes, rerun tests, and respond with gh pr comment. Keeps feature spec current.
---

# Techjays /pr-comments (gh)

Input: $ARGUMENTS (PR number/url or feature slug)

## Rules
- Use gh CLI to read comments.
- Address in small commits.
- Update feature spec if scope/test plan changes.

## Steps
1) Identify PR:
   - If feature slug: find PR via `gh pr list --head feature/<slug>`
2) Fetch comments:
   - `gh pr view <PR> --comments`
3) Group comments and implement fixes.
4) Run targeted tests + full gates if needed.
5) Respond using:
   - `gh pr comment <PR> --body "<response>"`
6) If needed, request re-review.

## Output
- Changes made
- Tests run
- Comment response drafted + sent


File: commands/submit.md
Markdown


---
description: Final gate before merge. Ensures PR checks green, feature spec marked Done, and provides post-merge verification checklist.
---

# Techjays /submit (gh)

Feature slug or PR: $ARGUMENTS

## Rules
- Must use gh CLI for status
- Feature spec must be up to date
- No merge unless checks are green (or explicit override)

## Steps
1) Identify PR (slug → `gh pr list --head feature/<slug>`).
2) Check CI:
   - `gh pr checks <PR>`
3) If failing:
   - fix and re-run
4) Confirm feature spec:
   - acceptance criteria met
   - tests listed are present
   - rollout notes complete
5) Set feature Status to `Done`.
6) Post-merge checklist:
   - smoke test endpoints/pages
   - monitor logs/metrics if applicable

## Output
- Merge-ready summary
- Post-merge checklist



4. Configuration Settings
Add these settings to allow the agent to run GitHub commands without constant permission prompts.
File: .claude/settings.json
JSON


{
  "permissions": {
    "defaultMode": "bypassPermissions",
    "allow": [ "Bash", "Bash(gh:*)", "Bash(git:*)", "Write", "Edit", "Read", "WebFetch", "Task" ]
  }
}



5. Developer "Happy Path" Cheatsheet
(Distribute this quick-reference guide to the team)
Action
Command
1. One-time Setup
/onboard
2. Start Feature
/feature-new user-ledger-export
3. Plan Work
/planner user-ledger-export
4. Implement
/execute user-ledger-export
5. Add Tests
/tests user-ledger-export
6. Open PR
/pr user-ledger-export
7. Fix PR Issues
/pr-comments user-ledger-export
8. Finalize
/submit user-ledger-export


