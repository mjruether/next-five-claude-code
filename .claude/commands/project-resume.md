---
argument-hint: "project-name [additional-context]"
---

# Project Resume Command

## Variables
PROJECT_NAME: First argument from $ARGUMENTS
ADDITIONAL_CONTEXT: Remaining arguments from $ARGUMENTS

## PROJECT_NAME Resolution
If PROJECT_NAME is empty or not provided:
1. **Get current branch**: Use `git branch --show-current`
2. **Branch validation**:
   - If branch is `main` or `master`: **REJECT** - Cannot infer plan name from main branch
   - If branch starts with `features/`: Extract project name after `features/` (e.g., `features/user-auth` → `user-auth`)
   - If branch has other format: Use full branch name as PROJECT_NAME
3. **Error handling**: If on main/master and no PROJECT_NAME provided, respond: "Please provide PROJECT_NAME or switch to a feature branch (e.g., `git checkout -b features/my-project`)"

## Usage
`/project-resume $ARGUMENTS`

## Description
Refreshes context and explores the project for files related to a specific plan. This command helps you quickly get up to speed on a particular development phase or feature by reviewing relevant documentation and exploring related code.

## Parameters
- `PROJECT_NAME`: The name of the project directory (e.g., "conversation-context", "content-screening", "question-update-screener")
- `ADDITIONAL_CONTEXT`: Optional additional context or specific areas to focus on

## Execution Steps

### Step 1: Read Core Project Documentation
Read the following files to establish project context:
1. `project-plans/PROJECT_NAME/project-plan.md` - Main plan documentation
2. `project-plans/PROJECT_NAME/task-checklist.md` - Detailed task breakdown and status
3. `CLAUDE.md` - Project overview and development guidelines
4. `documents/queue-system.md` - Queue system architecture (if relevant)
5. `documents/follow-notification-system.md` - Notification system (if relevant)

### Step 2: Analyze Plan Status
- Review the task checklist to understand current completion status
- Identify completed vs pending tasks
- Note any blocking issues or dependencies

### Step 3: Explore Related Code
Based on the plan content, explore relevant code files:
- Use Glob and Grep tools to find related implementation files
- Read key files, handlers, services, and repositories mentioned in the plan
- Check database migrations in `supabase/migrations/` for schema changes
- Verify current implementation status matches documented progress
- Look for related test files in `api/http_handlers/tests/` and service test directories

### Step 4: Provide Context Summary
Provide a comprehensive summary including:
- Plan overview and objectives
- Current completion status
- Key files and systems involved
- Next steps or areas needing attention
- Any issues or blockers identified

### Step 5: Focus on Additional Context
If ADDITIONAL_CONTEXT is provided, deep-dive into those specific areas:
- Search for relevant files and implementations
- Analyze current state vs requirements
- Provide specific recommendations or observations

## Example Usage

```bash
# Get context on conversation context implementation
/project-resume conversation-context "I want to understand the current promotion system implementation and what's needed for testing"

# Review content screening architecture 
/project-resume content-screening "Focus on the screening service and how it integrates with the promotion system"

# Explore a specific feature plan
/project-resume question-update-screener "How does the question update screening work with the existing systems?"
```

## File Discovery Patterns
The command should intelligently discover related files using these patterns:
- `api/**/*[plan-keywords]*` - Implementation files
- `supabase/migrations/**/*[plan-keywords]*` - Database schema changes
- `api/http_handlers/**/*[plan-keywords]*` - HTTP handlers
- `api/services/**/*[plan-keywords]*` - Business logic services
- `api/db/**/*[plan-keywords]*` - Database models and repositories
- Search for service names, model names, and feature keywords mentioned in the plan

## Output Format
Provide a structured response with:
1. **Plan Overview** - High-level summary of the plan
2. **Current Status** - What's completed, what's pending
3. **Key Files** - Important implementation files found
4. **System Integration** - How this plan integrates with other systems
5. **Next Steps** - Recommended actions or areas to focus on
6. **Additional Context Response** - Specific response to user's ADDITIONAL_CONTEXT

## Integration Notes
- Can be used before starting work on a existing project plans
- Helpful for code reviews and status updates