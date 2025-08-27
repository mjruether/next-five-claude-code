---
argument-hint: "project-name"
---

# Project Plan Generator Command

## Variables
PROJECT_NAME: $ARGUMENTS

## PROJECT_NAME Resolution
If PROJECT_NAME is empty or not provided:
1. **Get current branch**: Use `git branch --show-current`
2. **Branch validation**:
   - If branch is `main` or `master`: **REJECT** - Cannot infer project name from main branch
   - If branch starts with `features/`: Extract project name after `features/` (e.g., `features/user-auth` → `user-auth`)
   - If branch has other format: Use full branch name as PROJECT_NAME
3. **Error handling**: If on main/master and no PROJECT_NAME provided, respond: "Please provide PROJECT_NAME or switch to a feature branch (e.g., `git checkout -b features/my-project`)"

## Usage
`/project-plan $ARGUMENTS`

## Description
Generate a comprehensive project plan after exploring and discussing requirements, using context in the current session.

Creates three files for implementation planning and execution.

## CRITICAL: Project Plan Content Guidelines

### 🚨 HIGH-LEVEL APPROACH ONLY
**Project plans should focus on APPROACH and STRATEGY, not exact implementations:**

- ✅ **GOOD**: "Extend GameRepository interface with autocomplete-optimized method"
- ✅ **GOOD**: "Add validation for minimum character requirements using project patterns"
- ✅ **GOOD**: "Create reusable search component following SvelteKit conventions"
- ✅ **GOOD**: "Implement keyboard navigation using established event handling patterns"

- ❌ **AVOID**: Complete code implementations, exact function signatures, full component code
- ❌ **AVOID**: Specific variable names, detailed implementation logic
- ❌ **AVOID**: Line-by-line code examples or complete file contents

### Why High-Level Approach?
- **Developer autonomy**: Coding standards and approaches may not be known at planning time
- **Flexibility**: Implementation details often change during development
- **Focus on decisions**: Plans should capture architectural decisions and rationale
- **Avoid assumptions**: Don't assume specific patterns that may not align with codebase

### What TO Include:
- **Architectural decisions** and reasoning
- **Implementation strategy** and approach
- **File/directory structure** and organization
- **Integration points** and dependencies
- **Technical considerations** and tradeoffs
- **Testing strategy** and coverage areas
- **Performance requirements** and constraints

### Testing Strategy Requirements:
- **Distributed Testing**: Each implementation task must be immediately followed by its corresponding test task
- **Backend-First Rule**: API endpoints, services, and repositories must be tested before any frontend work begins
- **Test Granularity**: Individual test tasks for each endpoint, service method, and component (not bundled testing phases)
- **Integration Points**: Specific tests for API contracts, service interfaces, and component interactions
- **Dependency Validation**: Tests must validate that backend APIs work correctly before frontend consumes them

### 🚨 CRITICAL: Backend Integration Requirements
- **Utilize Existing Services**: When backend APIs, services, or endpoints already exist, the frontend implementation MUST connect to and use them with real HTTP calls
- **No Placeholder Pattern**: Never create placeholder/mock functions when real backend services are available - this is incomplete implementation
- **Functional Integration**: "Integration" means actual HTTP requests, data persistence, and end-to-end functionality - not just architectural readiness or compatible TypeScript interfaces
- **Complete Data Flow**: Frontend must demonstrate complete request → backend → database → response → UI update cycles
- **Backend Service Discovery**: During planning, identify existing backend services and explicitly plan their frontend integration
- **Red Flag Pattern**: Frontend architecture that mirrors backend capabilities but uses placeholder functions indicates fundamentally incomplete implementation

### What NOT to Include:
- **Complete code examples** (brief snippets for illustration only)
- **Exact function signatures** (describe purpose and approach instead)
- **Variable naming** (let developer choose appropriate names)
- **Detailed implementation logic** (focus on what, not how)
- **Bundled testing phases** (avoid large "create all tests" tasks at the end)

## Execution Steps

### Step 1: Git Workflow Setup
1. **Check current branch**: Use `git branch --show-current` to see current branch
2. **Branch management**:
   - If current branch starts with `features/`: Continue with current branch (user already created appropriate feature branch)
   - If NOT on a `features/` branch: Create and switch to `features/PROJECT_NAME`
3. **Prepare for planning**: Ensure we're on appropriate feature branch before creating plan

### Step 2: Project Setup
1. Clean project name: lowercase, hyphens instead of spaces, remove special characters
2. Create directory: `project-plans/PROJECT_NAME/`

### Step 3: Generate Files

#### File 1: project-plan.md
Comprehensive implementation plan including:
- Current state analysis from our exploration
- Problem statement and proposed solution
- Database schema changes with migrations (complete specifications)
- Services and files to create/modify (architectural approach with specific file paths)
- Implementation phases with dependencies
- Interface definitions and repository changes (complete interface contracts)
    - Prefer exetending functionality of very similar functions over adding new variations with only slight differences in functionality
- Sequence diagram of key logic flows
```mermaid
sequenceDiagram
    participant Handler
    participant ServiceA
    participant ServiceB
    participant RepositoryZ
    participant ResponseBuilder
    
    Handler->>ServiceA: processRequest()
    ServiceA->>ServiceB: validateData() - does abc
    ServiceB->>RepositoryZ: saveEntity() - does xyz and saves
    RepositoryZ-->>ServiceB: Save confirmation
    ServiceB-->>ServiceA: Processing complete
    ServiceA->>ResponseBuilder: buildResponse() - formats data
    ResponseBuilder-->>ServiceA: Formatted response
    ServiceA-->>Handler: Final response
```
- HTTP layer changes (endpoints, handlers) - approach and strategy
- **Testing strategy for each layer** with immediate test-after-implementation approach
- **Backend-first testing mandate**: All API endpoints and services must be tested before frontend work
- Configuration and deployment steps
- Success metrics and rollback strategy

##### GUIDELINES: 
- **Database schemas and interface definitions should be COMPLETE and DETAILED** - these are critical contracts
- **Provide specific file paths** for existing files that need extension or modification
- **Service layer and business logic should be architectural approach** rather than complete implementations
- **HTTP handlers and frontend components should be strategic outlines** that leave implementation freedom
- **This approach provides concrete foundations while allowing flexibility in implementation details**
- If there is any ambiguity regarding the task or domain, explore the project for answers or ask the user for clarification.

#### File 2: task-checklist.md
Detailed task checklist with:
- Phase-by-phase breakdown focused on coding tasks only
- Specific deliverable tasks with file paths (what to modify, not how)
- **Integrated testing strategy**: Tests immediately follow implementation (not bundled at end)
- Priority ordering (High/Medium/Low)
- Time estimates and dependencies
- Checkbox format for TodoWrite integration
- **Exclude operational tasks**: deployment, monitoring, A/B testing, documentation

##### CRITICAL: Integration Testing Organization
**Tests must be written immediately after each implementation, not bundled together:**

**Backend-First Testing and Integration Rule:**
- **API handlers and services MUST be tested before UI work begins**
- **Frontend components MUST consume tested, working APIs with real HTTP calls**
- **Integration tests validate complete functional contract**: Not just API structure, but actual data flow and persistence

**Phase Sequencing:**
1. **Backend Implementation**: API endpoints, services, repositories
2. **Backend Testing**: Integration tests, unit tests, API contract validation
3. **Frontend Implementation**: Components, API clients, UI logic **that makes real HTTP calls to tested backend services**
4. **Frontend Testing**: Component tests, integration with **actual backend APIs** (not mocks)
5. **End-to-End Testing**: Full workflow testing **with real data persistence** across the stack

### Output Format Requirements
Each section should provide:
- **Executive Summary** (1-2 sentences)
- **Key Implementation Points** (bulleted list)
- **File Paths and Specifics** (for immediate action)
- **Dependencies and Order** (what must come first)

### Time Estimation Guidelines
- **Simple file changes** (add field): 15-30 minutes
- **New service creation**: 2-6 hours depending on complexity
- **Handler modifications**: 1-4 hours per handler
- **Database migrations**: 1-3 hours including testing
- **Integration tests**: 1-2 hours per endpoint/service (distributed, not bundled)
- **Component tests**: 1-2 hours per major component
- **End-to-end integration**: 2-4 hours for complete workflow testing

### Step 4: Execution
1. Generate both files based on conversation context
2. Confirm successful creation
3. Provide file paths to user
4. Summarize what was captured in the plan

### Step 5: Commit Project Plan
1. **Get user name for git author**: Ask user "What is your name for git commits?" if not already established
2. **Configure git author**: Set git author to "[user-name] + Claude Code" format using `git config user.name "[user-name] + Claude Code"`
3. **Add plan files to git**: Stage the newly created project plan files
4. **Create commit**: Commit with message "Add PROJECT_NAME project plan and task checklist"
5. **Confirm commit**: Verify the plan has been committed to the feature branch
6. **Inform user**: Tell user they can use `/execute-plan PROJECT_NAME` to begin implementation

## Important Notes
- **Use ONLY after thorough exploration and discussion**
- Base content on actual conversation and discoveries
- Include specific file paths, method names, implementation details
- Make tasks concrete and measurable
- Capture architectural decisions and reasoning from discussion
- **Focus on coding tasks only**: Exclude deployment, monitoring, A/B testing, documentation tasks
- **High-level approach only**: Avoid complete code implementations

## Prerequisites Check
Before generating the plan, verify:
- [ ] We have explored the relevant codebase areas
- [ ] We addressed any remaining ambiguities
- [ ] We understand the current architecture and patterns
- [ ] We have discussed the proposed solution approach
- [ ] We have identified integration points and dependencies
- [ ] We have agreed on the implementation strategy
- [ ] We understand the testing strategy (backend-first, distributed testing)
- [ ] Git repository is in a workable state

**If any of these are missing**: Prompt the user to first work together to understand requirements and integration points before creating the final implementation plan.

## Progress Tracking
- Use TodoWrite tool to track plan generation progress
- Mark major sections as completed for user visibility
- Update todos as you create each section of the plan

## Git Workflow Details

### Branch Management Logic
```bash
# Check current branch
CURRENT_BRANCH=$(git branch --show-current)

# Only create new feature branch if not already on a features/ branch
if [[ "$CURRENT_BRANCH" != features/* ]]; then
    TARGET_BRANCH="features/PROJECT_NAME"
    git checkout -b "$TARGET_BRANCH" 2>/dev/null || git checkout "$TARGET_BRANCH"
    echo "Created/switched to feature branch: $TARGET_BRANCH"
else
    echo "Already on feature branch: $CURRENT_BRANCH - continuing with current branch"
fi
```

### Plan Commit Process
```bash
# Configure git author (after getting user's name)
git config user.name "[user-name] + Claude Code"

# Add project plan files
git add project-plans/PROJECT_NAME/

# Commit the plan
git commit -m "Add PROJECT_NAME project plan and task checklist

- Comprehensive implementation plan with phases and dependencies
- Detailed task checklist for TodoWrite integration
- Ready for implementation with /execute-plan PROJECT_NAME"
```

## Command Behavior
- **If context is sufficient**: Create feature branch, generate files, and commit plan
- **If context is incomplete**: Guide the user through exploration first, then offer to run `/make-plan PROJECT_NAME` again

## Benefits of Git Integration
- **Clean workflow**: Plan is committed on feature branch from the start
- **Version control**: Project plan is tracked and can be referenced later
- **Branch isolation**: All work (planning and implementation) happens on feature branch
- **Clear commits**: Separate commits for planning vs implementation phases
- **Collaboration ready**: Other developers can see the plan and contribute