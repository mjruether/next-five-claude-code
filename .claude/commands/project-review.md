---
argument-hint: "project-name"
---

# Review Plan Command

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
`/project-review $ARGUMENTS`

## Description
Review the implementation of a project plan to ensure coding standards compliance and consistency with existing codebase conventions. Prioritizes maintaining consistency over introducing new patterns. Be highly critical of code smells and design choices. 

**CRITICAL**: Must update both task checklists to reflect completed work for progress persistence. 
 
## Required Update Pattern 
``` 
1. Review completed tasks in project-plans/PROJECT_NAME/task-checklist.md 
2. Cross-reference with actual git changes and implementation 
3. IMMEDIATELY update checklist: [ ] → [x] for verified completed tasks 
5. Sync deliverable status and implementation details 
``` 
 
**Task checklist must be updated - never defer to later.** 

## Execution Steps

### Step 1: Git Workflow Setup
1. **Check current branch**: Use `git branch --show-current` to see current branch
2. **Branch management**:
   - If current branch starts with `features/`: Continue with current branch (user already created appropriate feature branch)
   - If NOT on a `features/` branch: Create and switch to `features/PROJECT_NAME`
3. **Get user name for git author**: Ask user "What is your name for git commits?" if not already established
4. **Configure git author**: Set git author to "[user-name] + Claude Code" format using `git config user.name "[user-name] + Claude Code"`
5. **Commit current state**: Create a commit with all current changes to capture the implementation state
   - Use commit message: "Implement PROJECT_NAME - ready for review"
   - This ensures we have a complete changeset to review

### Step 2: Project Plan Discovery
1. **Search project-plans directory**: Look in `project-plans/` for directories matching or similar to `PROJECT_NAME`
2. **Fuzzy matching**: If exact match not found, look for similar names (partial matches, hyphen variations, etc.)
3. **Validation**: If no related project plan found, inform user and exit
4. **Confirmation**: If multiple potential matches found, list them for user confirmation

### Step 3: Load Project Context
1. Read the project plan from the identified project directory
2. Read the task checklist from the identified project directory
3. Read any additional files in the project plan directory
4. Understand what was supposed to be implemented

### Step 3.5: Task Checklist Review & Development Plan Sync 
1. **Locate task checklist**: Find `/project-plans/PROJECT_NAME/task-checklist.md` file in the project plans directory 
2. **Review completion status**: Analyze which tasks are marked as completed (checked) vs incomplete 
3. **⚠️ CRITICAL: Individual Subtask Verification**: 
   - **NEVER trust high-level phase completion checklists** - they may be inaccurate
   - **Check each subtask individually** by examining the actual implementation
   - **Compare task descriptions against actual git changes** to verify accurate completion
   - **Mark tasks as incomplete** if implementation is missing, broken, or doesn't match requirements
4. **Cross-reference with implementation**: Compare completed tasks against actual git changes 
5. **Document incomplete tasks**: For any unchecked tasks, determine if they were: 
   - Actually completed but not marked (update checklist) 
   - Intentionally skipped (document reasoning) 
   - Forgotten/missed (flag for completion) 
   - Out of scope for current implementation phase (note for future)
6. **🚨 CRITICAL SYNC STEP**: For any task that was completed: 
   - **IMMEDIATELY** update `/project-plans/PROJECT_NAME/task-checklist.md`: [ ] → [x] 
   - **Add implementation details and timestamps to the task checklist file** 
 
**⚠️ FAILURE TO UPDATE TASK CHECKLIST = INCONSISTENT PROJECT STATUS** 

#### **Task Checklist Update Pattern** 
``` 
# Update task status in project-plans/PROJECT_NAME/task-checklist.md 
# Mark completed tasks: [ ] → [x] 
# Add implementation timestamps and details 
# Include technical notes about what was accomplished 
``` 

### Step 4: Analyze Implementation Against Git Changes
1. **Get complete changeset**: Use `git diff main...HEAD` to see all changes in the feature branch
2. **Review all modified/created files**: Use `git diff --name-status main...HEAD` for file list
3. **Compare planned vs actual implementation**: Identify what was implemented vs what was planned
4. **Analyze commit history**: Use `git log main..HEAD --oneline` to see implementation progression

### Step 4.5: Analyze Related Files and Integration Context
1. **Identify calling files**: For each modified function/method, find all files that call these functions
   - Use Grep to search for function calls across the codebase
   - Identify handler files that use modified services
   - Find test files that exercise the modified functionality
   - Locate factory files that create modified services

2. **Analyze dependency chain**: For each modified service, examine what it calls
   - Read repository interfaces and implementations used by modified services
   - Check external service dependencies and their interfaces
   - Review configuration dependencies and their usage patterns
   - Examine error handling and validation logic in called functions

3. **Review integration points**: Understand how changes affect the broader system
   - **HTTP Handlers**: How do API endpoints integrate with modified services?
   - **Database Operations**: How do repository changes affect data access patterns?
   - **Service Interactions**: How do modified services interact with existing services?
   - **Factory Dependencies**: How do factory changes affect service instantiation?

4. **Analyze impact scope**: Determine the full extent of implementation changes
   - **Upstream Impact**: What calling code might be affected by interface changes?
   - **Downstream Impact**: How do changes in called dependencies affect the implementation?
   - **Cross-cutting Concerns**: How do changes affect logging, error handling, authentication?
   - **Configuration Impact**: Do changes require new environment variables or settings?

5. **Read complete implementation context**: Build comprehensive understanding
   - **Read calling handlers**: Understand how new services are used in HTTP endpoints
   - **Read called repositories**: Understand data access patterns and constraints
   - **Read test implementations**: Understand expected behavior and edge cases
   - **Read factory implementations**: Understand dependency injection and configuration

6. **Validate integration patterns**: Ensure changes follow established patterns
   - **Service Layer Integration**: Do modified services integrate properly with existing service patterns?
   - **Repository Layer Integration**: Do database changes follow existing repository patterns?
   - **Error Propagation**: Do errors flow correctly through the call stack?
   - **Transaction Handling**: Are database transactions handled consistently?

#### **Integration Analysis Commands**
```bash
# Find all files that call modified functions
grep -r "FunctionName" --include="*.go" .

# Find all files that import modified packages
grep -r "import.*package/path" --include="*.go" .

# Find test files for modified functionality
find . -name "*_test.go" -exec grep -l "ModifiedService\|ModifiedFunction" {} \;

# Find handlers that use modified services
grep -r "ServiceName" api/http_handlers/ --include="*.go"
```

#### **Context Building Strategy**
- **Start with git changes**: Use git diff as the foundation
- **Expand to callers**: Read files that use the modified functionality
- **Examine called dependencies**: Read what the modified code depends on
- **Build complete picture**: Understand the full integration flow
- **Validate patterns**: Ensure consistency with existing codebase patterns 

### Step 5: Standards Compliance Review

#### **CLAUDE.md Compliance Check**
- [ ] **Context Handling**: Every function has `ctx context.Context` as first parameter
- [ ] **Tracing**: First line of every function is `trace.TraceWithContext(ctx)`
- [ ] **Repository Pattern**: Constructors use global `GormDb`, no arguments
- [ ] **Service Constructors**: Both `NewService()` and `NewServiceWithDependencies()` patterns
- [ ] **Interface Implementation**: Compile-time checks with `var _ Interface = (*Implementation)(nil)`
- [ ] **Mock Implementation**: Files named `{interface_name}_mock.go` in `interfaces/mocks/`
- [ ] **Error Handling**: Custom errors from `/api/errors/`, `BadRequestError` for validation
- [ ] **Factory Pattern**: Used appropriately for services with multiple dependencies

#### **Database Standards**
- [ ] **GORM Conventions**: Proper use of `Find` vs `First/Get/Take/Last`
- [ ] **Publish Status**: Correct patterns (`!= deleted` vs `= published`)
- [ ] **Time Handling**: Use `RFC3339Time` and utilities from `./api/utils/utc_time.go`
- [ ] **Query Performance**: No NULL checks in WHERE clauses, use status enums

#### **API Standards**
- [ ] **RESTful Paths**: Follow `/{access_level}/{version}/{resource}/{action}` pattern
- [ ] **HTTP Methods**: Correct usage (GET, POST, PUT, PATCH, DELETE)
- [ ] **Status Codes**: Proper codes (200, 201, 204, 400, 401, 403, 404, 409)
- [ ] **Named Functions**: All handlers are named functions (required for Swagger)
- [ ] **Swagger Annotations**: Proper `@Summary`, `@Description`, `@Tags` (entity-first ordering)
- [ ] **HATEOAS**: All responses include `_links` section

#### **Testing Standards**
- [ ] **Integration Tests**: Located in `/api/http_handlers/tests/`
- [ ] **Test Organization**: Use testify/suite for service tests
- [ ] **Mock Usage**: Import from `interfaces/mocks`, fresh instances per test
- [ ] **Permission Testing**: Test with different user roles (admin, owner, other, anon)

### Step 6: Consistency Analysis

#### **File Organization Consistency**
- [ ] **Directory Structure**: Files placed in correct directories matching existing patterns
- [ ] **Naming Conventions**: File names follow established patterns
- [ ] **Import Organization**: Imports organized consistently with existing files
- [ ] **Package Organization**: Code grouped logically within packages

#### **Code Pattern Consistency**
- [ ] **Error Handling Patterns**: Consistent with existing error handling
- [ ] **Validation Patterns**: Field validation follows existing approaches
- [ ] **Response Formatting**: API responses match existing format and structure
- [ ] **Database Patterns**: Query patterns match existing repository methods
- [ ] **Service Patterns**: Business logic organization matches existing services

#### **Interface Consistency**
- [ ] **Method Signatures**: Interface methods follow existing parameter/return patterns
- [ ] **Interface Naming**: Consistent with existing interface naming (`*Interface` suffix)
- [ ] **Mock Implementation**: Mocks follow existing mock patterns and location

### Step 7: Generate Review Report

#### **Compliance Summary**
- **✅ Compliant Areas**: List what follows standards correctly
- **⚠️ Violations Found**: Specific violations with file paths and line numbers
- **🔧 Consistency Issues**: Areas where implementation differs from existing patterns

#### **Detailed Findings**
For each violation or inconsistency:
- **File**: Specific file path
- **Issue**: What standard/pattern is violated
- **Current**: What the code currently does
- **Expected**: What it should do to match standards/patterns
- **Fix**: Specific code changes needed

#### **Priority Recommendations**
- **High Priority**: Standards violations that could cause bugs or maintenance issues
- **Medium Priority**: Consistency issues that make codebase harder to maintain
- **Low Priority**: Minor style inconsistencies

#### **Implementation Quality Assessment**
- **Plan Adherence**: How well implementation matches the original plan
- **Task Completion**: Analysis of project task checklist status vs actual implementation 
- **Code Quality**: Assessment of maintainability and readability
- **Test Coverage**: Evaluation of testing completeness
- **Documentation**: Assessment of code documentation and comments

#### **Task Checklist Analysis & Updates** 
- **Completed Tasks**: List of tasks marked as done with verification against implementation 
  - **✅ Checklist Updated**: Show before/after of checklist changes made 
- **Incomplete Tasks**: Tasks not checked with explanation of why: 
  - ✅ **Actually Completed**: Tasks that were done but not marked (MUST update checklist) 
  - ⏭️ **Intentionally Skipped**: Tasks skipped with documented reasoning 
  - ❌ **Missed/Forgotten**: Tasks that should have been completed but weren't 
  - 🔮 **Future Scope**: Tasks intentionally deferred to later phases 
 
#### **🚨 MANDATORY CHECKLIST UPDATE REPORT** 
- **File Updated**: Show task checklist changes made 
- **Completion Status**: Updated task completion status in project directory

### Step 8: Actionable Fixes

#### **Immediate Fixes Required**
List specific changes needed with:
- File paths and line numbers
- Exact code changes
- Rationale for each change

#### **Optional Improvements**
Suggestions for better consistency:
- Patterns that could be improved
- Areas for refactoring to match existing code better

## Important Notes 
- **🚨 CRITICAL: Task Checklist Updates**: MUST update project task checklist to reflect completed work 
- **Consistency over innovation**: Existing patterns take precedence over "better" new approaches 
- **Maintenance focus**: Prioritize changes that improve long-term maintainability 
- **Standards compliance**: CLAUDE.md standards are non-negotiable 
- **Progress persistence**: Updates must persist across context resets 
- **Specific feedback**: Provide exact file paths, line numbers, and code snippets 
- **Actionable recommendations**: Each finding should include specific fix instructions 
 
## Prerequisites Check 
Before running review: 
- [ ] Implementation has been completed (or partially completed) 
- [ ] Git repository is in a clean or commitable state 
- [ ] Project plan directory exists in `project-plans/` (will be discovered automatically) 
- [ ] Task checklist `project-plans/PROJECT_NAME/task-checklist.md` exists and is accessible for updates 
 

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

# Configure git author (after getting user's name)
git config user.name "[user-name] + Claude Code"

# Commit current state for review
git add .
git commit -m "Implement PROJECT_NAME - ready for review" || echo "No changes to commit"
```

### Review Analysis Commands
```bash
# Get complete changeset from main branch
git diff main...HEAD

# List all changed files with status
git diff --name-status main...HEAD

# Show commit history for this feature
git log main..HEAD --oneline

# Get detailed file changes for each modified file
git diff main...HEAD -- [specific-file-path]
```

## Review Scope
- **Git changeset**: All files modified/created in the feature branch
- **Planned implementation**: Files mentioned in the project plan
- **Related existing files**: Files that interact with the new implementation  
- **Test files**: Verify tests follow testing standards
- **Configuration files**: Check any config changes for consistency

## Command Output
The review will generate:
1. **Project plan identification**: Confirm which project plan was found and used
2. **Git changeset summary**: What files were actually changed
3. **Implementation coverage**: What was planned vs what was implemented
4. **🚨 TASK CHECKLIST UPDATES**: Show exact updates made to: 
   - `project-plans/PROJECT_NAME/task-checklist.md` (before/after task status) 
5. **Standards compliance report**: Specific violations with fixes 
6. **Consistency analysis**: How well changes match existing patterns 
7. **Task completion verification**: Confirm checklist reflects current implementation status 
8. **Actionable fix list**: Exact changes needed with file paths and line numbers 
 
### Expected Update Pattern Output 
``` 
✅ UPDATED project-plans/PROJECT_NAME/task-checklist.md: 
   [ ] Create content screening service → [x] Create content screening service (completed 2025-01-02) 
  
✅ CHECKLIST UPDATED: Task checklist now reflects completed implementation 
``` 

## Project Plan Discovery Examples
```bash
# Exact match
/review-plan component-name-embedding
# Finds: project-plans/component-name-embedding/

# Fuzzy matching examples
/review-plan component-name
# Could find: project-plans/component-name-embedding/

/review-plan embedding
# Could find: project-plans/component-name-embedding/

/review-plan search-enhancement  
# Could find: project-plans/component-name-embedding/ if it mentions search
```