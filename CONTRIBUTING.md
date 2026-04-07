# For Contributors

## Development

```bash
# Clone
git clone https://github.com/middleranger/autopilot.git
cd autopilot

# Test your changes
./autopilot.sh --help
```

## Adding New Skills

1. Create skill directory in `skills/<skill-name>/`
2. Add `SKILL.md` with frontmatter (name + description)
3. Add optional `scripts/`, `references/`, `assets/`
4. Test the skill
5. Submit PR

## Skill Template

```markdown
---
name: my-skill
description: What this skill does and when to use it. Include trigger phrases.
---

# My Skill

## When to Use

Describe situations where this skill triggers.

## Process

1. Step one
2. Step two
3. Step three

## Configuration

Any config needed from config.yaml
```

## Testing Skills

```bash
# Run specific skill in isolation
./scripts/test-skill.sh my-skill
```

## Releasing

1. Update version in `autopilot.sh`
2. Update CHANGELOG.md
3. Tag release: `git tag v1.0.0`
4. Push: `git push origin v1.0.0`
