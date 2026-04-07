# Autopilot

A self-contained AI-driven development system. Takes an app idea and executes the full build flow — from PRD to production.

---

## What This Is

Autopilot is a **development workflow engine** that uses AI agents to:
1. **Plan** — Write PRDs, create implementation plans, break into issues
2. **Build** — Execute vertical slices, test, commit, deploy
3. **Iterate** — Move from idea to working app autonomously

Think of it as CI/CD for the entire development lifecycle, not just deployment.

---

## Quick Start

```bash
# 1. Clone autopilot
git clone <repo-url> autopilot
cd autopilot

# 2. Install skills
./scripts/install-skills.sh

# 3. Configure your project
cp config.example.yaml config.yaml
# Edit: add repo, tech stack, deployment target

# 4. Start with an idea
./autopilot.sh "Build a social media scheduler like Typefully"
```

---

## The Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                        AUTOPILOT FLOW                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  APP IDEA                                                       │
│     ↓                                                           │
│  ┌──────────────┐                                               │
│  │ write-a-prd  │ → Creates GitHub issue with full PRD          │
│  └──────┬───────┘                                               │
│         ↓                                                       │
│  ┌──────────────┐                                               │
│  │  prd-to-plan  │ → Creates ./plans/<feature>.md               │
│  └──────┬───────┘                                               │
│         ↓                                                       │
│  ┌──────────────┐                                               │
│  │ prd-to-issues │ → Creates GitHub issues (vertical slices)    │
│  └──────┬───────┘                                               │
│         ↓                                                       │
│  ┌─────────────────────────────────────────┐                    │
│  │         DEVELOPMENT LOOP                │                    │
│  │                                         │                    │
│  │  While issues remain:                   │                    │
│  │    1. Pick highest priority issue       │                    │
│  │    2. Implement (tracer bullet)        │                    │
│  │    3. npm run test                      │                    │
│  │    4. npm run typecheck                 │                    │
│  │    5. npm run build (verify)            │                    │
│  │    6. Playwright E2E tests               │                    │
│  │    7. Commit & push                      │                    │
│  │    8. Deploy                             │                    │
│  │    9. Close issue → next                 │                    │
│  │                                         │                    │
│  └─────────────────────────────────────────┘                    │
│         ↓                                                       │
│  APP DEPLOYED                                                   │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

## Status Tracking

Autopilot automatically tracks issue progress through the pipeline with **GitHub labels** and **progress comments**:

### Labels Applied

| Label | Meaning |
|-------|---------|
| `autopilot` | Issue is managed by autopilot |
| `autopilot:todo` | Waiting to be picked up |
| `autopilot:in-progress` | Currently being worked on |
| `autopilot:failed` | Failed at some pipeline stage |
| `autopilot:done` | Successfully completed |

### Pipeline Stages

Each stage posts a comment to the issue:

1. **🚀 Init** — Issue picked up, pipeline starting
2. **🔧 Implement** — Agent implementing vertical slice
3. **🧪 Test** — Unit tests running
4. **📘 TypeCheck** — TypeScript validation
5. **🏗️ Build** — Production build
6. **🎭 E2E** — Playwright end-to-end tests
7. **🔀 PR** — Pull Request created
8. **✅ Merge** — Auto-merge enabled (if configured)
9. **🚀 Deploy** — Deployed to staging
10. **🎉 Done** — Issue completed with duration

### Example Progress Comment

```markdown
## 🧪 Test

✅ Unit tests passed
12 tests passed in 2.4s

_Updated by autopilot_
```

---

## Video Recording

Autopilot captures **Playwright videos** during E2E tests and attaches them to the GitHub issue as proof the feature works.

### Setup

1. Copy the video-enabled config:
```bash
cp autopilot/templates/playwright.config.ts playwright.config.ts
```

2. Or add video to your existing config:
```typescript
use: {
  video: {
    mode: 'on',
    size: { width: 1280, height: 720 }
  },
}
```

### What Happens

When E2E tests pass:
- Videos are saved to `test-results/videos/`
- Videos are uploaded to the GitHub issue as comments
- Label `has-video` is added to the issue
- Videos show the feature working end-to-end

### Video Upload Limits

- Videos < 25MB are attached directly to the issue
- Larger videos are referenced in comments (check CI artifacts)
- Videos provide proof of working features for code review

---

## Pull Request Workflow

Autopilot creates a **Pull Request** for each issue. This enables code review and keeps the main branch protected.

### How It Works

```
Issue #42 picked up
    ↓
Branch created: autopilot/issue-42
    ↓
Changes committed to branch
    ↓
PR created: feat: Issue title
    ↓
Auto-merge enabled (if configured)
    ↓
PR merges when all checks pass
    ↓
Issue closed
```

### Configuration

```yaml
pull_requests:
  enabled: true              # Create PRs for each issue
  branch_prefix: "autopilot" # Branch naming pattern
  base_branch: "main"        # PR target branch
  auto_merge: true           # Auto-merge after checks pass
```

### Auto-Merge

When `auto_merge: true`:
- PR is created with quality gate results
- Auto-merge is enabled (squash → merge → rebase)
- PR merges automatically when CI passes
- Issue is closed after merge

When `auto_merge: false`:
- PR is created but not auto-merged
- Human review required before merging
- Issue stays open until manual merge

### PR Contents

Each PR includes:
- **Title**: `feat: Issue title`
- **Body**: Summary, changes list, related issue
- **Labels**: `autopilot`
- **Comments**: Quality gate results, test videos
- **Closes**: Reference to original issue

### Direct Commit Mode

If you prefer direct commits (no PRs):

```yaml
pull_requests:
  enabled: false
```

Changes will be committed directly to the base branch.

---

## Core Skills

| Skill | Purpose | Trigger |
|-------|---------|---------|
| `write-a-prd` | Create product requirements via interview | New feature idea |
| `prd-to-plan` | Convert PRD to phased plan | PRD exists |
| `prd-to-issues` | Break plan into GitHub issues | Plan approved |
| `triage-issue` | Investigate bugs, create TDD fix plan | Bug reported |
| `tdd` | Test-driven development loop | Issue has TDD plan |

---

## Project Structure

```
autopilot/
├── README.md              # This file
├── autopilot.sh           # Main entry script
├── config.yaml            # Your project configuration
│
├── skills/                # AI skills (self-contained)
│   ├── write-a-prd/
│   ├── prd-to-plan/
│   ├── prd-to-issues/
│   ├── triage-issue/
│   └── tdd/
│
├── templates/             # Reusable templates
│   ├── prd-template.md
│   ├── plan-template.md
│   └── issue-template.md
│
├── scripts/               # Orchestration scripts
│   ├── install-skills.sh
│   ├── start-phase.sh     # Plan → Issues
│   └── dev-loop.sh        # Build → Test → Deploy
│
└── examples/              # Example configurations
    ├── saas-app.yaml
    └── mobile-app.yaml
```

---

## Configuration

`config.yaml` defines your project:

```yaml
project:
  name: "unheard"
  repo: "middlerange/content"
  type: "saas"  # saas | mobile | api | static

tech_stack:
  frontend: "react-vite-tailwind"
  backend: "cloudflare-workers"
  database: "drizzle-sqlite"
  testing: "vitest-playwright"

deployment:
  platform: "cloudflare"
  staging_url: "https://staging.unheard.io"
  production_url: "https://unheard.io"

workflow:
  # Stop for human review at these points
  hitl_points:
    - "prd_approval"      # After PRD written
    - "plan_approval"     # After plan created
    - "deploy_production" # Before prod deploy
  
  # Can run autonomously
  afk_enabled:
    - "issue_implementation"
    - "testing"
    - "commit"
    - "deploy_staging"
```

---

## Usage Modes

### Mode 1: Fully Autonomous (AFK)

```bash
./autopilot.sh "Build a Reddit-like forum" --mode=afk
```

Runs the entire flow without stopping. Best for:
- MVPs with clear requirements
- Internal tools
- Prototypes

### Mode 2: Human-in-the-Loop (HITL)

```bash
./autopilot.sh "Build a Reddit-like forum" --mode=hitl
```

Stops at configured checkpoints for approval. Best for:
- Production apps
- Complex architectures
- Client projects

### Mode 3: Single Phase

```bash
# Just write the PRD
./autopilot.sh --phase=prd "Idea description"

# Just create issues from existing PRD
./autopilot.sh --phase=issues --prd=#123
```

---

## The Development Loop

Once issues are created, the dev loop executes each one:

```
For each issue:
  1. READ context (PRD, plan, codebase)
  2. IMPLEMENT (smallest vertical slice)
  3. TEST (npm run test)
  4. TYPECHECK (npm run typecheck)
  5. BUILD (npm run build)
  6. E2E (playwright test)
  7. COMMIT (clear message referencing issue)
  8. DEPLOY (staging or production)
  9. CLOSE (issue marked complete)
```

---

## Key Principles

1. **Vertical Slices Only** — Each issue cuts through ALL layers
2. **Tracer Bullets** — Thin end-to-end slices, demoable at each phase
3. **One at a Time** — No parallel work. Finish one issue, then next.
4. **Build Always Works** — Never commit broken builds
5. **Test at Every Layer** — Unit → Integration → E2E

---

## Requirements

- GitHub CLI (`gh`) authenticated
- Node.js + npm/pnpm/yarn
- Playwright installed
- OpenClaw or compatible AI agent runtime

---

## Example: Building Unheard

```bash
# 1. Configure
cat > config.yaml << 'EOF'
project:
  name: "unheard"
  repo: "middlerange/content"
  type: "saas"

tech_stack:
  frontend: "react-vite-tailwind"
  backend: "cloudflare-workers"
  database: "drizzle-sqlite"
  testing: "vitest-playwright"

deployment:
  platform: "cloudflare"
  staging_url: "https://staging.unheard.io"
  production_url: "https://unheard.io"

workflow:
  hitl_points: ["prd_approval", "deploy_production"]
  afk_enabled: ["issue_implementation", "testing", "commit"]
EOF

# 2. Run autopilot
./autopilot.sh "AI-powered social media scheduler. One-time purchase alternative to Typefully/Postiz. Supports Twitter/X, LinkedIn, Reddit. Self-hosted on Cloudflare."

# 3. Approve PRD (HITL checkpoint)
# 4. Approve Plan (HITL checkpoint)
# 5. Let it build (AFK)
# 6. Approve production deploy (HITL checkpoint)
```

---

## Customization

### Add New Skills

Drop skill folders into `skills/`. Follow the skill template:

```
skills/my-skill/
├── SKILL.md          # Frontmatter + instructions
├── scripts/          # (optional) Helper scripts
├── references/       # (optional) Docs
└── assets/           # (optional) Templates
```

### Modify Templates

Edit files in `templates/` to change:
- PRD format
- Issue structure
- Commit message format

### Add Hooks

Create `hooks/` directory for custom scripts:

```
hooks/
├── pre-prd.sh        # Runs before PRD creation
├── post-commit.sh    # Runs after each commit
└── pre-deploy.sh     # Runs before deploy
```

---

## Troubleshooting

**Issue: Skills not triggering**
- Check SKILL.md frontmatter is valid YAML
- Ensure `name` and `description` fields exist

**Issue: Build fails repeatedly**
- Check `config.yaml` tech_stack matches your repo
- Review `npm run build` output in logs

**Issue: Deploy fails**
- Verify deployment credentials
- Check staging/production URLs are accessible

---

## License

MIT — Use at your own risk. This is an autonomous coding system. Review all changes before deploying to production.

---

## Credits

Skills adapted from [mattpocock/skills](https://github.com/mattpocock/skills).
Workflow inspired by vertical slice architecture and tracer bullet development.
