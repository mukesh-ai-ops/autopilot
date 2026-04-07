#!/bin/bash
#
# Autopilot Main Entry Script
# Usage: ./autopilot.sh [options] "App idea description"
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
MODE="hitl"
PHASE="all"
PRD_NUMBER=""
IDEA=""
CONFIG_FILE="config.yaml"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --mode=*)
      MODE="${1#*=}"
      shift
      ;;
    --phase=*)
      PHASE="${1#*=}"
      shift
      ;;
    --prd=*)
      PRD_NUMBER="${1#*=}"
      shift
      ;;
    --config=*)
      CONFIG_FILE="${1#*=}"
      shift
      ;;
    -h|--help)
      echo "Usage: ./autopilot.sh [options] 'App idea description'"
      echo ""
      echo "Options:"
      echo "  --mode=afk|hitl      Run mode (default: hitl)"
      echo "  --phase=all|prd|plan|issues|dev"
      echo "                       Run specific phase only"
      echo "  --prd=#123           Use existing PRD issue number"
      echo "  --config=file.yaml   Use alternate config file"
      echo "  -h, --help           Show this help"
      echo ""
      echo "Examples:"
      echo "  ./autopilot.sh 'Build a todo app'"
      echo "  ./autopilot.sh --mode=afk 'Build a todo app'"
      echo "  ./autopilot.sh --phase=issues --prd=#123"
      exit 0
      ;;
    *)
      if [[ -z "$IDEA" ]]; then
        IDEA="$1"
      fi
      shift
      ;;
  esac
done

# Validate config exists
if [[ ! -f "$CONFIG_FILE" ]]; then
  echo -e "${RED}Error: Config file not found: $CONFIG_FILE${NC}"
  echo "Copy config.example.yaml to config.yaml and customize it."
  exit 1
fi

# Load config
PROJECT_NAME=$(grep "name:" "$CONFIG_FILE" | head -1 | cut -d'"' -f2)
REPO=$(grep "repo:" "$CONFIG_FILE" | head -1 | cut -d'"' -f2)

echo -e "${BLUE}╔════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║              AUTOPILOT v1.0                  ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Project:${NC} $PROJECT_NAME"
echo -e "${GREEN}Repo:${NC} $REPO"
echo -e "${GREEN}Mode:${NC} $MODE"
echo -e "${GREEN}Phase:${NC} $PHASE"
echo ""

# Phase 1: PRD Creation
if [[ "$PHASE" == "all" || "$PHASE" == "prd" ]]; then
  if [[ -z "$PRD_NUMBER" ]]; then
    echo -e "${YELLOW}▶ Phase 1: Writing PRD${NC}"
    echo "Idea: $IDEA"
    echo ""
    echo "Triggering: write-a-prd skill"
    echo "This will create a GitHub issue with the full PRD."
    echo ""
    
    if [[ "$MODE" == "hitl" ]]; then
      echo -e "${YELLOW}HITL Checkpoint:${NC} Please review and approve the PRD before continuing."
      echo "Run: ./autopilot.sh --phase=plan --prd=#<number>"
      exit 0
    fi
  fi
fi

# Phase 2: Plan Creation
if [[ "$PHASE" == "all" || "$PHASE" == "plan" ]]; then
  echo -e "${YELLOW}▶ Phase 2: Creating Implementation Plan${NC}"
  echo "Triggering: prd-to-plan skill"
  echo "Output: ./plans/<feature>.md"
  echo ""
  
  if [[ "$MODE" == "hitl" ]]; then
    echo -e "${YELLOW}HITL Checkpoint:${NC} Review the plan before creating issues."
    echo "Run: ./autopilot.sh --phase=issues --prd=#<number>"
    exit 0
  fi
fi

# Phase 3: Issue Creation
if [[ "$PHASE" == "all" || "$PHASE" == "issues" ]]; then
  echo -e "${YELLOW}▶ Phase 3: Creating GitHub Issues${NC}"
  echo "Triggering: prd-to-issues skill"
  echo "Creates: GitHub issues for each vertical slice"
  echo ""
fi

# Phase 4: Development Loop
if [[ "$PHASE" == "all" || "$PHASE" == "dev" || "$PHASE" == "issues" ]]; then
  echo -e "${YELLOW}▶ Phase 4: Development Loop${NC}"
  echo "Starting: ./scripts/dev-loop.sh"
  echo ""
  
  # Run the development loop
  ./scripts/dev-loop.sh "$CONFIG_FILE"
fi

echo ""
echo -e "${GREEN}✓ Autopilot complete${NC}"
