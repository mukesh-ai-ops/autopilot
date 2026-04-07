# Using Autopilot as a Skill

This document explains how to use Autopilot as a skill in AI agent systems.

## Method 1: Install via OpenClaw Skills

```bash
# Add autopilot as a skill
openclaw skills install middleranger/autopilot

# Or manually
git clone https://github.com/middleranger/autopilot.git ~/.openclaw/skills/autopilot
```

## Method 2: Direct Agent Invocation

Point any agent to the SKILL.md:

```
"Please read and follow the autopilot skill at:
https://raw.githubusercontent.com/middleranger/autopilot/main/SKILL.md

Then help me build: [your idea here]"
```

## Method 3: Repository Clone

```bash
# Clone standalone
git clone https://github.com/middleranger/autopilot.git
cd autopilot

# Configure and run
cp config.example.yaml config.yaml
# Edit config.yaml
./autopilot.sh "Your app idea"
```

## Method 4: Sub-agent Spawn

From a parent agent, spawn autopilot as a sub-agent:

```bash
# The sub-agent receives the SKILL.md as instructions
# and executes the full workflow
```

## Agent Instructions

When using Autopilot as a skill, the agent should:

1. **Read SKILL.md first** — This gives the high-level workflow
2. **Read sub-skills as needed** — write-a-prd, prd-to-plan, etc.
3. **Follow the flow** — PRD → Plan → Issues → Dev Loop
4. **Respect HITL checkpoints** — Stop for human approval where configured
5. **Run quality gates** — Test, typecheck, build, E2E before commit

## Trigger Phrases

Agents should activate autopilot when hearing:
- "build an app"
- "autopilot"
- "create a project"
- "development workflow"
- "from idea to production"
- "vertical slice development"
- "tracer bullet"

## Configuration

The agent should prompt the user for:
- Project name
- GitHub repo (owner/name)
- Tech stack (or suggest based on project type)
- Deployment platform
- AFK vs HITL mode preference

Then generate `config.yaml` before starting.

## Integration Points

### GitHub CLI
Ensure `gh` is authenticated:
```bash
gh auth status || gh auth login
```

### Quality Gates
Always run in sequence:
1. `npm run test`
2. `npm run typecheck`
3. `npm run build`
4. `npx playwright test`

### Deployment
Respect the `hitl_points` config — if `deploy_production` is in HITL points, stop for approval.

## Example Agent Session

```
User: "Build me a Reddit-like forum"

Agent: "I'll use autopilot to build this. First, let me configure the project.

Project name: reddit-clone
Repo: (your-github-username)/reddit-clone
Tech stack: React + Node.js + PostgreSQL?
Mode: HITL (I'll stop for approvals)

[Creates config.yaml]

Starting Phase 1: Writing PRD...
[Runs write-a-prd skill]
[Creates GitHub issue #1 with full PRD]

Checkpoint: Please review the PRD at github.com/.../issues/1
Reply 'continue' when ready to proceed."
```

## Customization

Agents can extend autopilot by:
- Adding new sub-skills to `skills/`
- Modifying templates in `templates/`
- Adding hooks in `hooks/`
- Customizing `config.yaml` for specific project types

## Troubleshooting

**Skill not triggering**: Ensure SKILL.md frontmatter is valid YAML with `name` and `description`.

**Sub-skills not found**: Check that `skills/<name>/SKILL.md` exists for each sub-skill.

**Config not loading**: Verify `config.yaml` is in the working directory when running `autopilot.sh`.

## License

MIT — See LICENSE file
