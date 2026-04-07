#!/bin/bash
#
# Install skills from the autopilot skills directory
# Usage: ./scripts/install-skills.sh
#

SKILLS_DIR="$(dirname "$0")/../skills"

echo "Installing autopilot skills..."
echo ""

for skill_dir in "$SKILLS_DIR"/*/; do
  if [[ -d "$skill_dir" ]]; then
    skill_name=$(basename "$skill_dir")
    echo "✓ Found skill: $skill_name"
  fi
done

echo ""
echo "Skills are self-contained in the skills/ directory."
echo "No additional installation needed."
echo ""
echo "To use a skill, reference it by name:"
echo "  write-a-prd, prd-to-plan, prd-to-issues, triage-issue, tdd"
