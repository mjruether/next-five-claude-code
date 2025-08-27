---
argument-hint: "feature-description"
---

# Parallel Feature Exploration

## Usage
`/project-explore $ARGUMENTS`

## Variables
FEATURE_DESCRIPTION: $ARGUMENTS

## Instructions

You are conducting a comprehensive phased exploration of the project based on this feature description:

**FEATURE_DESCRIPTION**

Execute analysis in **4 phases** to ensure proper dependency management and information flow between tasks.
- DO NOT pause between phases unless you need some specific information from the user.
- For each delegated Task, request a detailed report of findings.

### Prerequisites Check - Mandatory Questions
Before starting exploration, ensure user has answered:
- [ ] What is the specific feature/problem being solved?
- [ ] What entities/tables are involved?
- [ ] Are there any similar existing features in the codebase?
- [ ] What are the expected user-facing changes?
- [ ] Any performance or scale requirements?

**If any prerequisites are unclear**: Ask user for clarification before proceeding

### Progress Tracking
- Use TodoWrite tool to track phase completion
- Mark phases as in_progress/completed for user visibility
- Update todos as you move through the exploration process

### Pre Exploration

**Search for existing documentation**
- Read documents in the following directories if their name appears to be related to the feature description. Relevent information or document names/paths should be provided to future tasks to increase accuracy and efficiency.
   - documents/product
   - documents/technical
- **IMPORTANT** Use a Task tool to perform this discovery
   - **SCOPE LIMITATION**: Search ONLY in the directories `documents/product` and `documents/technical` - do not search the entire codebase
   - Pass in the "FEATURE_DESCRIPTION" and instruct the agent to limit its search to only these two directories
   - Return important documentation found in these directories that relates to the feature
   - Only return what might be related to the task at hand, and discard information to reduce noise / unused context

### Core Exploration Strategy

### Phase 1: Foundation Analysis (3 tasks in parallel using the Task tool)

**Task 1: Architecture & Service Implementation Analysis**
- Analyze the feature description to understand implementation requirements
- Search for existing similar functionality in the codebase (services, handlers, repositories)
- Identify architectural patterns that would fit this feature following project conventions
- Map potential integration points with existing services and dependencies
- Assess complexity and recommend implementation approach following factory patterns
- When designing interfaces / functions, prefer extending functions over adding new variations with only slight differences
- Consider repository pattern, service layer, and factory implementations
- Identify configuration changes needed in ApplicationSettings and environment-specific requirements
- Plan external service integrations (Supabase, AI services) and worker settings if background processing is needed
- Consider deployment and monitoring implications

**Task 2: Database Schema & Migration Analysis**
- Design PostgreSQL database schema changes needed for the feature
- Analyze impact on existing Supabase tables and relationships
- Plan migrations following project naming conventions
- Consider performance implications, indexing needs, and Row Level Security (RLS) policies
- Document data validation and business rules
- Plan model structs and repository implementations
- Consider view creation for complex queries

**Task 3: Business Logic & Service Integration Analysis**
- Analyze business logic requirements and service interactions
- Map integration points with existing services (AI services, content screening, etc.)
- Consider how the feature fits with existing systems
- Plan service method signatures and validation logic
- Consider error handling patterns and custom error types
- Map potential dependencies on external services (Supabase, AI providers)
- Consider feature flags and rollout strategies using existing patterns

### Phase 2: API Design (1 task)

**Task 4: REST API & HTTP Handler Design Analysis**
- **CONSIDER**: If this task doesn't involve http requests, skip and proceed to Phase 3.
- Design REST API endpoints needed for the described feature following project patterns
- Analyze existing HTTP handlers to ensure consistency with authentication middleware
- Define request/response schemas and data models following one-struct-per-file pattern
- Consider authentication, authorization, and validation needs using existing middleware
- **For admin functionality**: Consider PostgREST API and Supabase Graph capabilities for admin pages (consumer website does not use these)
- Use Context7 to get Supabase documentation and search for "graph" or "postgrest" when admin features are involved
- Document integration points with existing APIs and HATEOAS link generation
- Determine if new handlers are needed or existing endpoints can be extended
- Plan Swagger documentation requirements
- Use findings from Phase 1 (architecture, database, business logic, configuration) as input

### Phase 3: Client Implementation & Testing (2 tasks in parallel using the Task tool)

**Task 5: Frontend & UI Implementation Planning**
- Analyze UI/UX requirements from the feature description
- Identify existing components that could be reused or extended
- Plan new components and their integration points
- Consider responsive design and accessibility requirements
- Map user interaction flows and state management needs
- Use API design from Phase 2 to plan frontend API integration

**Task 6: Testing Strategy & Integration Test Planning**
- Plan comprehensive testing approach following project patterns
- Design integration tests for HTTP handlers using existing test framework
- Plan unit tests for services using testify/mock patterns
- Consider test data setup and cleanup strategies
- Plan for using `./shell-scripts/testing/run-test-group.sh` for test execution
- Map testing dependencies and mock requirements following co-located mock patterns
- Use API endpoints from Phase 2 and frontend flows from Task 3 as input

### Phase 4: Implementation Readiness (1 task)

**Task 7: Implementation Readiness & Context Synthesis**
- Synthesize findings from all previous phases into clear technical understanding
- Identify key architectural decisions and their rationale
- Ensure understanding of critical integration points and dependencies discovered
- Assess implementation complexity and potential risks
- Prepare comprehensive context for project planning phase
- Note any remaining unknowns or areas requiring further investigation
- Validate that sufficient information exists to proceed with project planning
- **IMPORTANT**: If you need any clarification on the task or architecture, ask the user.

### Execution Guidelines

1. **Execute phases SEQUENTIALLY** - wait for all tasks in Phase N to complete before starting Phase N+1
2. **Within each phase, tasks run in PARALLEL** - use multiple Task tool calls in single message
3. **Clear phase completion markers** - explicitly state "Phase X Complete" before moving to next phase
4. **Focus on your assigned perspective** - don't duplicate other tasks' work within the same phase
5. **Use appropriate search tools** - leverage Grep, Glob, and file reading efficiently
6. **Document findings clearly** - provide concrete file paths and code examples
7. **Note any gaps or issues** - flag missing implementations or potential problems
8. **Pass information between phases** - later phases should build upon earlier findings

### Output Format Requirements
Each task should provide:
- **Executive Summary** (2-3 sentences)
- **Key Findings** (bulleted list)
- **File Paths Referenced** (for verification)
- **Recommendations** (actionable next steps)
- **Integration Points** (how this connects to other findings)

### Time Estimation Guidelines
- **Simple file changes** (add field): 15-30 minutes
- **New service creation**: 2-6 hours depending on complexity
- **Handler modifications**: 1-4 hours per handler
- **Database migrations**: 1-3 hours including testing
- **Integration tests**: 4-8 hours per major component

### Expected Deliverables

After all phases complete, provide:

1. **Feature Implementation Plan** - Comprehensive roadmap for building the described feature
2. **Architecture Proposal** - Recommended technical approach and integration strategy  
3. **Resource Requirements** - Files to create/modify, dependencies, and effort estimates
4. **Risk Assessment** - Potential challenges, blockers, and mitigation strategies
5. **Acceptance Criteria** - Specific, testable requirements for feature completion
6. **Implementation Priority** - Recommended order of development tasks and milestones

### Critical Success Factors

- **Sequential Execution**: Execute phases in order to ensure proper information flow
- **Parallel Efficiency**: Within each phase, run tasks concurrently for maximum speed
- **Depth**: Each task should provide thorough analysis within its domain
- **Clarity**: Findings should be actionable and well-documented
- **Coverage**: No aspect of the feature should be left unexplored
- **Information Flow**: Each phase should build upon the previous phase's findings

Begin phased analysis of the described feature immediately, starting with Phase 1.