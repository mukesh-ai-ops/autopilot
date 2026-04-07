#!/bin/bash
#
# Development Loop Script
# Implements: Pick Issue → Code → Test → Build → E2E → Commit → Deploy
#

set -e

CONFIG_FILE="${1:-config.yaml}"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Load config
REPO=$(grep "repo:" "$CONFIG_FILE" | head -1 | cut -d'"' -f2)
PROJECT_NAME=$(grep "name:" "$CONFIG_FILE" | head -1 | cut -d'"' -f2)

# Counters
TOTAL_ISSUES=0
COMPLETED_ISSUES=0
FAILED_ISSUES=0

log_info() {
  echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
  echo -e "${GREEN}[PASS]${NC} $1"
}

log_error() {
  echo -e "${RED}[FAIL]${NC} $1"
}

log_warn() {
  echo -e "${YELLOW}[WARN]${NC} $1"
}

# Get open issues
get_open_issues() {
  gh issue list --repo "$REPO" --state open --json number,title,labels --jq '.[] | select(.labels[]?.name | contains("autopilot")) | [.number, .title] | @tsv' 2>/dev/null || echo ""
}

# Run quality gates
run_gates() {
  log_info "Running quality gates..."
  
  # 1. Unit tests
  log_info "Running: npm run test"
  if npm run test; then
    log_success "Unit tests passed"
  else
    log_error "Unit tests failed"
    return 1
  fi
  
  # 2. Type checking
  log_info "Running: npm run typecheck"
  if npm run typecheck; then
    log_success "Type checking passed"
  else
    log_error "Type checking failed"
    return 1
  fi
  
  # 3. Build verification
  log_info "Running: npm run build"
  if npm run build; then
    log_success "Build successful"
  else
    log_error "Build failed"
    return 1
  fi
  
  # 4. E2E tests
  log_info "Running: npx playwright test"
  if npx playwright test; then
    log_success "E2E tests passed"
  else
    log_error "E2E tests failed"
    return 1
  fi
  
  return 0
}

# Process single issue
process_issue() {
  local ISSUE_NUMBER=$1
  local ISSUE_TITLE=$2
  
  log_info "=========================================="
  log_info "Processing Issue #$ISSUE_NUMBER: $ISSUE_TITLE"
  log_info "=========================================="
  
  # 1. Fetch issue details
  log_info "Fetching issue details..."
  gh issue view "$ISSUE_NUMBER" --repo "$REPO"
  
  # 2. Implementation phase
  log_info "Starting implementation..."
  log_info "Agent: Implement vertical slice with tests"
  
  # The actual implementation is done by the AI agent
  # This script just orchestrates the verification steps
  
  # 3. Run quality gates
  if run_gates; then
    log_success "All quality gates passed"
  else
    log_error "Quality gates failed"
    ((FAILED_ISSUES++))
    return 1
  fi
  
  # 4. Commit changes
  log_info "Committing changes..."
  git add -A
  git commit -m "feat: $ISSUE_TITLE

Implements #$ISSUE_NUMBER

- Changes made per issue requirements
- All tests passing
- Build verified"
  
  # 5. Push
  log_info "Pushing to remote..."
  git push
  
  # 6. Deploy to staging
  log_info "Deploying to staging..."
  npm run deploy:staging 2>/dev/null || log_warn "No staging deploy script found"
  
  # 7. Close issue
  log_info "Closing issue #$ISSUE_NUMBER..."
  gh issue close "$ISSUE_NUMBER" --repo "$REPO" --comment "Completed via autopilot. All gates passed."
  
  ((COMPLETED_ISSUES++))
  log_success "Issue #$ISSUE_NUMBER completed"
  
  return 0
}

# Main loop
main() {
  log_info "Starting development loop for: $PROJECT_NAME"
  log_info "Repo: $REPO"
  echo ""
  
  # Check we're in a git repo
  if ! git rev-parse --git-dir > /dev/null 2>&1; then
    log_error "Not in a git repository"
    exit 1
  fi
  
  # Check gh CLI is authenticated
  if ! gh auth status > /dev/null 2>&1; then
    log_error "GitHub CLI not authenticated. Run: gh auth login"
    exit 1
  fi
  
  # Process issues loop
  while true; do
    local ISSUES=$(get_open_issues)
    
    if [[ -z "$ISSUES" ]]; then
      log_info "No more open autopilot issues found"
      break
    fi
    
    # Get the first issue
    local FIRST_ISSUE=$(echo "$ISSUES" | head -1)
    local ISSUE_NUMBER=$(echo "$FIRST_ISSUE" | cut -f1)
    local ISSUE_TITLE=$(echo "$FIRST_ISSUE" | cut -f2)
    
    ((TOTAL_ISSUES++))
    
    if process_issue "$ISSUE_NUMBER" "$ISSUE_TITLE"; then
      log_info "Moving to next issue..."
    else
      log_error "Failed to process issue #$ISSUE_NUMBER"
      log_info "Continuing to next issue..."
    fi
    
    echo ""
  done
  
  # Summary
  echo ""
  log_info "=========================================="
  log_info "Development Loop Complete"
  log_info "=========================================="
  log_info "Total issues processed: $TOTAL_ISSUES"
  log_success "Completed: $COMPLETED_ISSUES"
  log_error "Failed: $FAILED_ISSUES"
  
  if [[ $FAILED_ISSUES -gt 0 ]]; then
    exit 1
  fi
  
  exit 0
}

main
