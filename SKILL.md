---
name: autopilot
description: Autonomous development workflow system. Use when the user wants to build an application from scratch, create a full development workflow, or run an AI-driven CI/CD pipeline that goes from idea to production. Triggers on phrases like 'build an app', 'autopilot', 'create a project', 'development workflow', or when setting up end-to-end automated development.
---

# Autopilot Skill

Autonomous development system that takes an app idea and executes the full flow: PRD → Plan → Issues → Build → Test → Deploy.

## When to Use

- Building a new application from scratch
- Setting up AI-driven development workflow
- Converting ideas into production code
- Running end-to-end automated CI/CD
- Creating structured development plans from PRDs

## Quick Start

```bash
# 1. Configure your project
cp config.example.yaml config.yaml
# Edit: Set project name, repo, tech stack, deployment

# 2. Run autopilot
./autopilot.sh "Your app idea here"
```

## The Flow

```
Idea → PRD (GitHub Issue) → Plan (local) → Issues (GitHub) → Dev Loop → Deployed
```

### Phase 1: Planning

**write-a-prd**: Creates a GitHub issue with full PRD via interview + codebase exploration

**prd-to-plan**: Converts PRD to `./plans/<feature>.md` with tracer bullet phases

**prd-to-issues**: Breaks plan into GitHub issues (vertical slices)

### Phase 2: Development Loop

**triage-issue**: Investigates bugs → GitHub issue with TDD plan

**tdd**: RED-GREEN-REFACTOR cycles per issue

For each issue:
1. Implement (smallest vertical slice)
2. `npm run test`
3. `npm run typecheck`
4. `npm run build`
5. Playwright E2E tests
6. Commit → Push
7. Deploy (staging → production)
8. Close issue → Next

### Issue Status Tracking

During the dev loop, autopilot updates each issue with:

**Labels:**
- `autopilot:in-progress` — Currently being worked on
- `autopilot:failed` — Failed at some stage (needs attention)
- `autopilot:done` — Successfully completed

**Progress Comments:**
Each pipeline stage posts a comment:
- 🚀 Init — Starting work
- 🔧 Implement — Coding in progress
- 🧪 Test — Unit test results
- 📘 TypeCheck — TypeScript status
- 🏗️ Build — Build verification
- 🎭 E2E — End-to-end test results
- 💾 Commit — Push confirmation
- 🚀 Deploy — Staging deployment
- ✅ Done — Completion with duration

**Video Evidence:**
- Playwright records videos during E2E tests
- Videos are uploaded to the GitHub issue
- Label `has-video` added when videos attached
- Provides proof of working features

**Pull Request Workflow:**
- Each issue becomes a PR (configurable)
- Branch naming: `autopilot/issue-{number}`
- Auto-merge can be enabled per config
- PR includes quality gate results and videos
- Issue closes when PR merges

This gives full visibility into what autopilot is doing without needing to check logs.

## Configuration

`config.yaml` defines your project:

```yaml
project:
  name: "my-app"
  repo: "username/repo"
  type: "saas"  # saas | mobile | api | static

tech_stack:
  frontend: "react-vite-tailwind"
  backend: "cloudflare-workers"
  database: "drizzle-sqlite"
  testing: "vitest-playwright"

deployment:
  platform: "cloudflare"
  staging_url: "https://staging.my-app.com"
  production_url: "https://my-app.com"

workflow:
  hitl_points: ["prd_approval", "deploy_production"]  # Human checkpoints
  afk_enabled: ["issue_implementation", "testing", "commit"]  # Autonomous

gates:
  test_coverage_min: 80
  typecheck_strict: true
  build_must_succeed: true
  e2e_must_pass: true
```

## Usage Modes

### AFK (Fully Autonomous)
```bash
./autopilot.sh "Build a todo app" --mode=afk
```
Runs entire flow without stopping.

### HITL (Human-in-the-Loop)
```bash
./autopilot.sh "Build a todo app" --mode=hitl
```
Stops at configured checkpoints for approval.

### Single Phase
```bash
./autopilot.sh --phase=prd "Idea"           # Just write PRD
./autopilot.sh --phase=plan --prd=#123      # Create plan from PRD
./autopilot.sh --phase=issues --prd=#123    # Create issues from PRD
./autopilot.sh --phase=dev                  # Run dev loop on existing issues
```

## Core Principles

1. **Vertical Slices**: Each issue cuts through ALL layers (DB → API → UI → Tests)
2. **Tracer Bullets**: Thin end-to-end slices, demoable at each phase
3. **One at a Time**: No parallel work. Finish one issue, then next.
4. **Build Always Works**: Never commit broken builds
5. **Test Every Layer**: Unit → Integration → E2E

## Sub-Skills

The `skills/` directory contains modular sub-skills:

| Skill | Purpose |
|-------|---------|
| `write-a-prd` | Create PRD via interview, file as GitHub issue |
| `prd-to-plan` | Convert PRD to phased implementation plan |
| `prd-to-issues` | Break PRD into GitHub issues (vertical slices) |
| `triage-issue` | Investigate bugs, create TDD-based fix plan |

Each sub-skill has its own SKILL.md with detailed instructions.

## Directory Structure

```
autopilot/
├── autopilot.sh           # Main entry point
├── config.yaml            # Your project config
├── skills/                # Sub-skills
│   ├── write-a-prd/SKILL.md
│   ├── prd-to-plan/SKILL.md
│   ├── prd-to-issues/SKILL.md
│   └── triage-issue/SKILL.md
├── scripts/
│   ├── dev-loop.sh        # Build → Test → Deploy loop
│   └── install-skills.sh  # Skill setup
└── templates/
    ├── prd-template.md
    ├── plan-template.md
    └── issue-template.md
```

## Requirements

- GitHub CLI (`gh`) authenticated
- Node.js + npm/pnpm/yarn
- Playwright for E2E tests
- OpenClaw or compatible AI agent runtime

## Examples

See `examples/` for sample configurations:
- `saas-app.yaml` — Like Unheard (Cloudflare, React, Drizzle)
- `mobile-app.yaml` — React Native + Supabase

## GitHub Repo

Clone and use:
```bash
git clone https://github.com/middleranger/autopilot.git
cd autopilot
./autopilot.sh "Your idea here"
```

## License

MIT — Use at your own risk. Review all changes before production deploy.
