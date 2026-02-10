Claude Code: Organization Standards & Configuration
Document Status: Living
Last Updated: 23-Jan-2026
Purpose: To define the standard directory structures, workflows, and configuration settings for using Claude Code within the engineering team.

1. Documentation Architecture
All projects must adhere to the following folder and file conventions to ensure the AI agent can effectively navigate and understand the codebase.
1.1. Feature Specifications
The core source of truth for all development tasks.
Path: docs/features/<feature-slug>.md
Index (Optional): docs/features/README.md (List of features and their status)
1.2. AI Context Maps ("Repo Map")
These files provide high-level context to the AI agent during onboarding or complex reasoning tasks.
Architecture: docs/ai/architecture.md
Code Structure: docs/ai/codestructure.md
Data Models: docs/ai/datamodel.md
Integrations: docs/ai/integrations.md
API Endpoints: docs/ai/api-endpoints.md
Utilities: docs/ai/utilities.md
Technical Debt: docs/ai/technical-debt.md

2. The Feature-First Workflow
To maintain code quality and context, we enforce a "Feature-First" workflow. This workflow must be codified in the project's system prompt.
Required Update to CLAUDE.md
Append the following section to the root CLAUDE.md file in every repository:
## Feature-first workflow (mandatory)
Documentation First: Every change must be tied to a Feature Spec located at docs/features/<feature-slug>.md.
Planning: The Planning phase must involve creating or updating the Feature Spec (defining objective, scope, impacted files, data model, test plan, and rollout).
Execution: Code generation and test creation must explicitly reference requirements defined in the Feature Spec.
Branching Strategy: Use the naming convention feature/<short_meaningful_name>.
Git Operations: Use the gh CLI for all GitHub operations (PR creation, comments, status checks).

3. Standard Templates
3.1. Feature Specification Template
Create new features by copying this template to docs/features/<feature-slug>.md.
Markdown


# Feature: <Human readable name>
**Slug:** <feature-slug>
**Status:** Draft | Planned | In Progress | In Review | Done
**Owner:** <team/role>
**Created:** <YYYY-MM-DD>
**Last updated:** <YYYY-MM-DD>

## 1. Objective
- What problem does this solve?
- Success metric / acceptance criteria

## 2. Scope
### In scope
- …
### Out of scope
- …

## 3. User Stories
- As a [role], I want [feature] so that [benefit]...

## 4. Requirements
### Functional Requirements
- FR1: …
- FR2: …

### Non-functional Requirements
- Performance:
- Security:
- Reliability:
- Observability:

## 5. UX / API Contract
- Screens / flows (if UI)
- API endpoints (if API)
- Example requests/responses (high level)

## 6. Data Model Impact
- New/changed tables/collections:
- Fields:
- Migrations:
- Backfill:
- Tenancy rules:

## 7. Integration Impact
- External services impacted:
- Webhooks/events:
- Auth method used:

## 8. Code Impact
### Files/modules likely to change
- `path/to/existing/file`
### New files/modules
- …

## 9. Test Plan
### Unit Tests
- …
### Integration Tests
- …
### E2E Tests
- …
### Regression Risks
- …

## 10. Rollout Plan
- Feature flag? (yes/no)
- Migration strategy
- Backward compatibility
- Deployment notes

## 11. Checklist
- [ ] Plan reviewed
- [ ] Tests added/updated
- [ ] Lint/test/build pass
- [ ] Docs updated
- [ ] PR raised
- [ ] PR approved



4. Security & Permissions Configuration
This configuration ensures the AI agent operates safely by default, preventing access to secrets and restricting risky shell commands.
File Location: .claude/settings.json
JSON


{
  "permissions": {
    "defaultMode": "plan",
    "allow": [
      "Bash(git status)",
      "Bash(git diff:*)",
      "Bash(git log:*)",
      "Bash(npm ci)",
      "Bash(npm install)",
      "Bash(npm run lint)",
      "Bash(npm run test:*)",
      "Bash(npm run build)",
      "Bash(pnpm install)",
      "Bash(pnpm lint)",
      "Bash(pnpm test:*)",
      "Bash(pnpm build)",
      "Bash(yarn install)",
      "Bash(yarn lint)",
      "Bash(yarn test:*)",
      "Bash(yarn build)"
    ],
    "deny": [
      "Read(./.env)",
      "Read(./.env.*)",
      "Read(./secrets/**)",
      "Bash(curl:*)",
      "Bash(wget:*)"
    ]
  }
}




