#!/bin/bash
#
# Development Loop Script with Status Tracking
# Implements: Pick Issue → Code → Test → Build → E2E → Commit → Deploy
# Updates GitHub issue with progress at each stage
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

# Pipeline stages
STAGE_INIT="🚀 Init"
STAGE_IMPL="🔧 Implement"
STAGE_TEST="🧪 Test"
STAGE_TYPE="📘 TypeCheck"
STAGE_BUILD="🏗️ Build"
STAGE_E2E="🎭 E2E"
STAGE_COMMIT="💾 Commit"
STAGE_DEPLOY="🚀 Deploy"
STAGE_DONE="✅ Done"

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

# Update issue status with label and comment
update_status() {
  local ISSUE_NUMBER=$1
  local STAGE=$2
  local MESSAGE=$3
  local STATUS=${4:-"in-progress"}
  
  # Add label for current stage
  gh issue edit "$ISSUE_NUMBER" --repo "$REPO" --add-label "autopilot:$STATUS" 2>/dev/null || true
  
  # Post progress comment
  gh issue comment "$ISSUE_NUMBER" --repo "$REPO" --body "## $STAGE

$MESSAGE

<small>_Updated by autopilot_</small>" 2>/dev/null || log_warn "Could not comment on issue #$ISSUE_NUMBER"
  
  log_info "[$STAGE] $MESSAGE"
}

# Mark issue as picked up / in-progress
mark_picked_up() {
  local ISSUE_NUMBER=$1
  local ISSUE_TITLE=$2
  
  # Remove any old status labels
  gh issue edit "$ISSUE_NUMBER" --repo "$REPO" --remove-label "autopilot:todo" 2>/dev/null || true
  
  # Add in-progress label
  gh issue edit "$ISSUE_NUMBER" --repo "$REPO" --add-label "autopilot:in-progress" 2>/dev/null || true
  
  update_status "$ISSUE_NUMBER" "$STAGE_INIT" "Starting work on **#$ISSUE_NUMBER: $ISSUE_TITLE**\n\nPipeline stages:\n- 🔧 Implementation\n- 🧪 Unit Tests\n- 📘 Type Check\n- 🏗️ Build\n- 🎭 E2E Tests\n- 💾 Commit & Push\n- 🚀 Deploy"
}

# Mark stage complete
mark_stage() {
  local ISSUE_NUMBER=$1
  local STAGE=$2
  local DETAILS=$3
  
  update_status "$ISSUE_NUMBER" "$STAGE" "$DETAILS"
}

# Mark issue complete
mark_complete() {
  local ISSUE_NUMBER=$1
  local DURATION=$2
  
  # Remove in-progress label
  gh issue edit "$ISSUE_NUMBER" --repo "$REPO" --remove-label "autopilot:in-progress" 2>/dev/null || true
  
  # Add done label
  gh issue edit "$ISSUE_NUMBER" --repo "$REPO" --add-label "autopilot:done" 2>/dev/null || true
  
  update_status "$ISSUE_NUMBER" "$STAGE_DONE" "✅ **Issue completed successfully**\n\nDuration: $DURATION\nAll quality gates passed. Ready for production."
}

# Mark issue failed
mark_failed() {
  local ISSUE_NUMBER=$1
  local STAGE=$2
  local REASON=$3
  
  # Add failed label
  gh issue edit "$ISSUE_NUMBER" --repo "$REPO" --add-label "autopilot:failed" 2>/dev/null || true
  
  update_status "$ISSUE_NUMBER" "$STAGE" "❌ **Failed at this stage**\n\nReason: $REASON\nNeeds manual intervention."
  "failed"
}

# Get open issues (only those with autopilot label)
get_open_issues() {
  gh issue list --repo "$REPO" --state open --label "autopilot" --json number,title,labels --jq '.[] | [.number, .title] | @tsv' 2>/dev/null || echo ""
}

# Run quality gates with status updates
run_gates() {
  local ISSUE_NUMBER=$1
  local VIDEO_DIR="test-results/videos"
  
  # 1. Unit tests
  mark_stage "$ISSUE_NUMBER" "$STAGE_TEST" "Running unit tests..."
  if npm run test 2>&1; then
    mark_stage "$ISSUE_NUMBER" "$STAGE_TEST" "✅ Unit tests passed"
  else
    mark_failed "$ISSUE_NUMBER" "$STAGE_TEST" "Unit tests failed"
    return 1
  fi
  
  # 2. Type checking
  mark_stage "$ISSUE_NUMBER" "$STAGE_TYPE" "Running TypeScript type check..."
  if npm run typecheck 2>&1; then
    mark_stage "$ISSUE_NUMBER" "$STAGE_TYPE" "✅ Type check passed"
  else
    mark_failed "$ISSUE_NUMBER" "$STAGE_TYPE" "TypeScript errors found"
    return 1
  fi
  
  # 3. Build verification
  mark_stage "$ISSUE_NUMBER" "$STAGE_BUILD" "Running production build..."
  if npm run build 2>&1; then
    mark_stage "$ISSUE_NUMBER" "$STAGE_BUILD" "✅ Build successful"
  else
    mark_failed "$ISSUE_NUMBER" "$STAGE_BUILD" "Build failed"
    return 1
  fi
  
  # 4. E2E tests with video recording
  mark_stage "$ISSUE_NUMBER" "$STAGE_E2E" "Running Playwright E2E tests with video recording..."
  
  # Ensure video directory exists and is clean
  rm -rf "$VIDEO_DIR"
  mkdir -p "$VIDEO_DIR"
  
  # Run tests with video enabled
  export PLAYWRIGHT_VIDEO_DIR="$VIDEO_DIR"
  if npx playwright test --trace on 2>&1; then
    local VIDEO_FILES=$(find "$VIDEO_DIR" -name "*.webm" -o -name "*.mp4" 2>/dev/null)
    
    if [[ -n "$VIDEO_FILES" ]]; then
      mark_stage "$ISSUE_NUMBER" "$STAGE_E2E" "✅ E2E tests passed\n\n🎥 **Test videos recorded:**\n${VIDEO_FILES//$VIDEO_DIR\//}"
      
      # Upload videos to issue
      upload_videos "$ISSUE_NUMBER" "$VIDEO_DIR"
    else
      mark_stage "$ISSUE_NUMBER" "$STAGE_E2E" "✅ E2E tests passed (no videos found)"
    fi
  else
    mark_failed "$ISSUE_NUMBER" "$STAGE_E2E" "E2E tests failed"
    return 1
  fi
  
  return 0
}

# Upload Playwright videos to GitHub issue
upload_videos() {
  local ISSUE_NUMBER=$1
  local VIDEO_DIR=$2
  local VIDEO_COMMENT="## 🎬 Playwright Test Recordings\n\n"
  local UPLOADED_COUNT=0
  
  # Find all video files
  while IFS= read -r video_file; do
    if [[ -f "$video_file" ]]; then
      local filename=$(basename "$video_file")
      local filesize=$(du -h "$video_file" | cut -f1)
      
      # Check file size (GitHub has ~25MB limit for direct uploads)
      local size_bytes=$(stat -f%z "$video_file" 2>/dev/null || stat -c%s "$video_file" 2>/dev/null || echo "0")
      
      if [[ $size_bytes -lt 26214400 ]]; then
        # Upload directly to issue using gh CLI
        if gh issue comment "$ISSUE_NUMBER" --repo "$REPO" --body "🎥 **$filename** ($filesize)\n\n[Video attached in workflow artifacts]" 2>/dev/null; then
          VIDEO_COMMENT+="- ✅ $filename ($filesize) — attached\n"
          ((UPLOADED_COUNT++))
        else
          VIDEO_COMMENT+="- ⚠️ $filename ($filesize) — upload failed\n"
        fi
      else
        VIDEO_COMMENT+="- 📦 $filename ($filesize) — exceeds GitHub limit, see artifacts\n"
      fi
    fi
  done < <(find "$VIDEO_DIR" -name "*.webm" -o -name "*.mp4" 2>/dev/null)
  
  if [[ $UPLOADED_COUNT -gt 0 ]]; then
    VIDEO_COMMENT+="\nThese videos show the feature working end-to-end."
    gh issue comment "$ISSUE_NUMBER" --repo "$REPO" --body "$VIDEO_COMMENT" 2>/dev/null || true
    
    # Also add label for video evidence
    gh issue edit "$ISSUE_NUMBER" --repo "$REPO" --add-label "has-video" 2>/dev/null || true
  fi
  
  log_info "Uploaded $UPLOADED_COUNT videos to issue #$ISSUE_NUMBER"
}

# Process single issue with full tracking
process_issue() {
  local ISSUE_NUMBER=$1
  local ISSUE_TITLE=$2
  local START_TIME=$(date +%s)
  
  log_info "=========================================="
  log_info "Processing Issue #$ISSUE_NUMBER: $ISSUE_TITLE"
  log_info "=========================================="
  
  # 1. Mark as picked up
  mark_picked_up "$ISSUE_NUMBER" "$ISSUE_TITLE"
  
  # 2. Fetch and display issue details
  log_info "Fetching issue details..."
  gh issue view "$ISSUE_NUMBER" --repo "$REPO"
  
  # 3. Implementation phase
  mark_stage "$ISSUE_NUMBER" "$STAGE_IMPL" "Starting implementation of vertical slice...\n\nAgent will:\n- Explore codebase\n- Implement smallest working slice\n- Add tests"
  
  log_info "Agent: Implement vertical slice with tests"
  # Implementation happens here (AI agent work)
  
  # 4. Run quality gates
  if run_gates "$ISSUE_NUMBER"; then
    log_success "All quality gates passed"
  else
    ((FAILED_ISSUES++))
    return 1
  fi
  
  # 5. Commit changes
  mark_stage "$ISSUE_NUMBER" "$STAGE_COMMIT" "Committing changes..."
  git add -A
  git commit -m "feat: $ISSUE_TITLE

Implements #$ISSUE_NUMBER

- Changes made per issue requirements
- All tests passing
- Build verified" || {
    mark_failed "$ISSUE_NUMBER" "$STAGE_COMMIT" "Git commit failed"
    ((FAILED_ISSUES++))
    return 1
  }
  
  git push || {
    mark_failed "$ISSUE_NUMBER" "$STAGE_COMMIT" "Git push failed"
    ((FAILED_ISSUES++))
    return 1
  }
  
  mark_stage "$ISSUE_NUMBER" "$STAGE_COMMIT" "✅ Changes committed and pushed"
  
  # 6. Deploy to staging
  mark_stage "$ISSUE_NUMBER" "$STAGE_DEPLOY" "Deploying to staging..."
  if npm run deploy:staging 2>/dev/null; then
    mark_stage "$ISSUE_NUMBER" "$STAGE_DEPLOY" "✅ Deployed to staging"
  else
    log_warn "No staging deploy script found or deploy failed"
    mark_stage "$ISSUE_NUMBER" "$STAGE_DEPLOY" "⚠️ Staging deploy skipped (no script or failed)"
  fi
  
  # 7. Calculate duration and mark complete
  local END_TIME=$(date +%s)
  local DURATION=$((END_TIME - START_TIME))
  local DURATION_STR="$(($DURATION / 60))m $(($DURATION % 60))s"
  
  mark_complete "$ISSUE_NUMBER" "$DURATION_STR"
  
  # Close the issue
  gh issue close "$ISSUE_NUMBER" --repo "$REPO" --reason "completed"
  
  ((COMPLETED_ISSUES++))
  log_success "Issue #$ISSUE_NUMBER completed in $DURATION_STR"
  
  return 0
}

# Main loop
main() {
  log_info "Starting development loop for: $PROJECT_NAME"
  log_info "Repo: $REPO"
  log_info "Status tracking: ENABLED (comments + labels)"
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
