# Changelog

All notable changes to Autopilot will be documented in this file.

## [1.0.0] - 2025-04-08

### Added
- Initial release
- Core workflow: PRD → Plan → Issues → Dev Loop → Deploy
- 4 built-in skills: write-a-prd, prd-to-plan, prd-to-issues, triage-issue
- AFK (autonomous) and HITL (human-in-the-loop) modes
- Configurable quality gates (tests, typecheck, build, E2E)
- Example configs for SaaS and mobile apps
- Development loop script with full verification pipeline

### Features
- Vertical slice architecture (tracer bullets)
- GitHub integration via gh CLI
- Support for multiple tech stacks
- Staging and production deployment hooks
- Progress tracking and issue management
