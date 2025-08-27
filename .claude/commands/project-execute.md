---
argument-hint: "project-name"
---

# Execute Plan Command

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
`/project-execute $ARGUMENTS`

## Description
Begin implementation of a project plan by loading the plan files and systematically working through the task checklist using TodoWrite for progress tracking.
 
## Execution Steps

### Step 1: Project Plan Discovery
1. **Search project-plans directory**: Look in `project-plans/` for directories matching or similar to `PROJECT_NAME`
2. **Fuzzy matching**: If exact match not found, look for similar names (partial matches, hyphen variations, etc.)
3. **Validation**: If no related project plan found, inform user and exit
4. **Confirmation**: If multiple potential matches found, list them for user confirmation

### Step 2: Load Project Context
1. **Read project plan**: Load `project-plan.md` from the identified project directory
2. **Read task checklist**: Load `task-checklist.md` from the identified project directory
3. **Read additional files**: Load any other documentation files in the project directory
4. **Understand scope**: Analyze the complete implementation requirements

### Step 3: Initialize Task Tracking
1. **Load checklist into TodoWrite**: Import all tasks from the task checklist
2. **Verify task structure**: Ensure all phases and tasks are properly loaded
3. **Resume validation**: If resuming an in-progress project, ALWAYS verify individual subtask completion:
   - **NEVER trust high-level phase completion checklists** - they may be inaccurate
   - **Check each subtask individually** by examining the actual implementation
   - **Compare task descriptions against actual git changes** to verify accurate completion
   - **Mark tasks as incomplete** if implementation is missing, broken, or doesn't match requirements
4. **Identify starting point**: Find the first task that needs to be completed
5. **Mark first task as in_progress**: Begin with the highest priority incomplete task

### Step 4: Begin Implementation
Start systematic implementation following these guidelines:

## Required Workflow Example 
``` 
1. Review project-plans/PROJECT_NAME/project-plan.md to understand the project
2. Load project-plans/PROJECT_NAME/task-checklist.md into TodoWrite 
3. Work on "Implement combo system" task 
4. Use TodoWrite to mark task as "completed" 
5. IMMEDIATELY update task-checklist.md: [ ] → [x] "Implement combo system" 
6. Continue to next task - progress now persists across sessions 
``` 

## Multi-Agent Task Delegation

### **Utilizing Multiple Sub-Agents**
When implementing complex features or working through multiple tasks, you can delegate work to multiple sub-agents in parallel:

1. **Task Analysis and Decomposition**
   - Analyze the overall implementation requirements
   - Identify tasks that can be executed independently
   - Group related tasks that share common context
   - Define clear boundaries between sub-agent responsibilities

2. **Define Common Interfaces Before Delegation**
   - **Data Models**: Define shared structs, interfaces, and types that multiple agents will use
   - **API Contracts**: Establish request/response formats for endpoints
   - **Database Schema**: Ensure all agents understand table structures and relationships
   - **Naming Conventions**: Document consistent naming patterns for files, functions, and variables
   - **Error Types**: Define custom error types that will be used across implementations

3. **Non-Overlapping Concerns**
   - Each sub-agent MUST have a specific, well-defined scope
   - Avoid overlapping file modifications between agents
   - Clearly separate concerns (e.g., one agent for API handlers, another for service layer)
   - Document which files/directories each agent owns

4. **Sub-Agent Task Instructions**
   When delegating to sub-agents, provide:
   - **Specific task description**: Clear scope of what to implement
   - **Common standards document**: Shared interfaces, models, and conventions
   - **File ownership**: Which files they should create/modify
   - **Integration points**: How their work connects with other components
   - **Testing requirements**: Specific tests they need to write

5. **Coordination and Tracking**
   The calling agent is responsible for:
   - **Progress tracking**: Monitor completion of all delegated tasks
   - **Integration verification**: Ensure all pieces work together
   - **Consistency checking**: Verify adherence to common standards
   - **Conflict resolution**: Handle any integration issues
   - **TodoWrite synchronization**: Update task completion across all sub-agent work

### **Example Multi-Agent Delegation Pattern**
```
Main Agent:
1. Define common interfaces and data models
2. Create shared types in appropriate directories
3. Delegate tasks:
   
   Sub-Agent 1: "Implement Game API Handlers"
   - Scope: /api/http_handlers/game_handlers.go
   - Use provided GameService interface
   - Follow HATEOAS response format
   - Write integration tests
   
   Sub-Agent 2: "Implement Game Service Layer"
   - Scope: /api/services/business/gameservice/
   - Implement GameServiceInterface
   - Use provided repository interfaces
   - Write unit tests with mocks
   
   Sub-Agent 3: "Implement Game Repository"
   - Scope: /api/db/repositories/game_repository.go
   - Implement GameRepositoryInterface
   - Follow GORM conventions
   - Handle publish status correctly

4. After sub-agents complete:
   - Verify all interfaces are properly implemented
   - Run integration tests across all layers
   - Update TodoWrite with completed tasks
```

### **Common Standards Template for Sub-Agents**
When delegating, provide this information:
```
## Common Standards for [Feature Name]

### Shared Interfaces
- Location: /api/[layer]/interfaces/
- Key interfaces: [List interfaces with methods]

### Data Models
- Request DTOs: /api/http/httprequests/
- Response DTOs: /api/http/httpresponses/
- Database models: /api/db/models/

### Error Handling
- Use errors.NewBadRequestError() for validation
- Use errors.NewNotFoundError() for missing resources
- Field validation format: map[string][]string

### Testing Standards
- Integration tests: /api/http_handlers/tests/
- Mock usage: Import from interfaces/mocks/
- Test all user roles: admin, owner, other, anon

### File Ownership
- Agent 1 owns: [file list]
- Agent 2 owns: [file list]
- Shared read-only: [file list]
```

## Key Implementation Requirements

### **CLAUDE.md Compliance**
- **Context Handling**: Every function must have `ctx context.Context` as first parameter
- **Tracing**: First line of every function must be `trace.TraceWithContext(ctx)`
- **Repository Pattern**: Constructors use global `GormDb`, no arguments
- **Service Constructors**: Create both `NewService()` and `NewServiceWithDependencies()` patterns
- **Interface Implementation**: Add compile-time checks with `var _ Interface = (*Implementation)(nil)`
- **Mock Implementation**: Files named `{interface_name}_mock.go` in `interfaces/mocks/`
- **Error Handling**: Use custom errors from `/api/errors/`, `BadRequestError` for validation
- **Factory Pattern**: Use appropriately for services with multiple dependencies

### **Database Standards**
- **GORM Conventions**: Proper use of `Find` vs `First/Get/Take/Last`
- **Publish Status**: Correct patterns (`!= deleted` vs `= published`)
- **Time Handling**: Use `RFC3339Time` and utilities from `./api/utils/utc_time.go`
- **Query Performance**: No NULL checks in WHERE clauses, use status enums

### **API Standards**
- **RESTful Paths**: Follow `/{access_level}/{version}/{resource}/{action}` pattern
- **HTTP Methods**: Correct usage (GET, POST, PUT, PATCH, DELETE)
- **Status Codes**: Proper codes (200, 201, 204, 400, 401, 403, 404, 409)
- **Named Functions**: All handlers are named functions (required for Swagger)
- **Swagger Annotations**: Proper `@Summary`, `@Description`, `@Tags` (entity-first ordering)
- **HATEOAS**: All responses include `_links` section

### **Testing Standards**
- **Integration Tests**: Located in `/api/http_handlers/tests/`
- **Test Organization**: Use testify/suite for service tests
- **Mock Usage**: Import from `interfaces/mocks`, fresh instances per test
- **Permission Testing**: Test with different user roles (admin, owner, other, anon)

## Implementation Workflow

### **Task Execution Pattern** 
1. **Read current task**: Understand what needs to be implemented
2. **Plan implementation**: Consider dependencies and integration points
3. **Implement code**: Follow all coding standards and patterns
4. **Write tests**: Create appropriate tests for the implemented functionality
5. **Run tests**: Use `./shell-scripts/testing/run-test-group.sh [TestName]` for integration tests
6. **Update checklist**:  
   - A Claude Code TodoWrite hook event will trigger a code review and then update the checklist.
7. **Move to next task**: Continue with next highest priority task

### **Phase-by-Phase Approach**
- **Execute tasks in priority order**: Work through High → Medium → Low priority phases
- **Complete phases systematically**: Finish all tasks in a phase before moving to next
- **Handle dependencies**: Ensure prerequisite tasks are completed first
- **Maintain quality**: Don't skip testing or validation steps
 
#### **Session vs Persistent State** 
- **TodoWrite = Session Memory**: Tracks current conversation progress 
- **task-checklist.md = Persistent Memory**: Survives context resets and session breaks 
- **🔄 SYNC REQUIREMENT**: These MUST stay synchronized in real-time, not batch updated. 
   - There is a hook event to keep these in sync.  IE, when there is TodoWrite event, a tasklist review is initiated automatically
 
#### **Context Reset Survival** 
The goal is that when context resets or new sessions start: 
1. Load existing project-plans/PROJECT_NAME/task-checklist.md 
2. Initialize TodoWrite from persistent checklist state 
3. Continue work from exact point where previous session ended 
4. No progress is ever lost between conversations 

## Critical Guidelines

### **Code Quality**
- **Follow existing patterns**: Consistency over innovation
- **Maintain compatibility**: Don't break existing functionality
- **Write comprehensive tests**: Test both success and error scenarios
- **Document integration points**: Show how features connect

### **Error Handling**
- **Use custom errors**: Implement proper error types from `/api/errors/`
- **Provide user-friendly messages**: Error messages should be suitable for UI display
- **Handle edge cases**: Consider and test boundary conditions
- **Fail gracefully**: Ensure system remains stable on errors

### **Performance Considerations**
- **Use proper indexes**: Ensure database queries are optimized
- **Monitor costs**: Be aware of embedding service and API usage
- **Implement efficiently**: Use batch operations where appropriate
- **Consider scaling**: Design for future growth

### **Security & Access Control**
- **Follow permission patterns**: Use existing access control mechanisms
- **Validate inputs**: Ensure all user inputs are properly validated
- **Protect sensitive data**: Handle secrets and keys appropriately
- **Test authorization**: Verify proper access control in tests

## Important Execution Notes

### **DO NOT**
- **Commit changes unless explicitly requested**: Only commit when user specifically asks
- **Skip testing**: Every major change should include tests
- **Break existing patterns**: Follow established codebase conventions
- **Rush implementation**: Take time to understand integration points

### **DO** 
- **🚨 SYNC IMMEDIATELY AFTER EVERY TodoWrite**: Update project-plans/PROJECT_NAME/task-checklist.md within the SAME response that uses TodoWrite 
- **Run tests after major changes**: Use the provided test scripts 
- **Update TodoWrite continuously**: Track progress throughout implementation 
- **Maintain checklist synchronization**: Never let session TodoWrite and persistent checklist diverge 
- **Initialize from persistent state**: Start each session by loading checklist state into TodoWrite 
- **Ask for clarification**: If requirements are unclear, ask questions 
- **Follow the plan**: Implement what was designed in the project plan 
 
### **Testing Requirements**
- **Use `./shell-scripts/testing/run-test-group.sh` for integration tests**: This handles environment setup
- **Run specific tests**: Target specific test functions rather than all tests
- **Test different user roles**: Verify permission boundaries work correctly
- **Validate responses**: Check HTTP status codes, response formats, and HATEOAS links

## Getting Started Instructions

1. **Load the project plan**: Read and understand the complete implementation scope
2. **Import tasks into TodoWrite**: Load the task checklist for progress tracking
3. **Identify starting point**: Find the first incomplete task in priority order
4. **Mark first task as in_progress**: Begin with the highest priority task
5. **Begin systematic implementation**: Work through tasks following all guidelines

## Prerequisites Check
Before executing plan:
- [ ] Project plan directory exists in `project-plans/` (will be discovered automatically)
- [ ] Development environment is set up and working
- [ ] Database is accessible and migrations can be run
- [ ] Test environment is configured properly

## Project Plan Discovery Examples
```bash
# Exact match
/execute-plan component-name-embedding
# Finds: project-plans/component-name-embedding/

# Fuzzy matching examples
/execute-plan component-name
# Could find: project-plans/component-name-embedding/

/execute-plan embedding
# Could find: project-plans/component-name-embedding/

/execute-plan search-enhancement  
# Could find: project-plans/component-name-embedding/ if it mentions search
```

Begin implementation now with Phase 1 tasks and work through incomplete tasks in order.