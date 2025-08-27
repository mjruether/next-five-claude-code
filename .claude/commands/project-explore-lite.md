---
argument-hint: "feature-description"
---

# Quick Feature Exploration

## Usage
`/project-explore-lite $ARGUMENTS`

## Variables
FEATURE_DESCRIPTION: $ARGUMENTS

## Instructions

You are conducting a focused exploration of the project for this feature:

**FEATURE_DESCRIPTION**

### Prerequisites Check
Before starting exploration, verify:
- [ ] Feature scope is clearly defined (not too broad for lite exploration)
- [ ] You understand what entities/components are involved
- [ ] This is appropriate for lite exploration (not a major architectural change)

**If scope seems too large**: Recommend using `/project-explore` instead

### Progress Tracking
- Use TodoWrite tool to track phase completion  
- Mark phases as in_progress/completed for user visibility
- Update todos as you move through the exploration process

### Complexity Guidelines
**Appropriate for lite exploration:**
- Single service modifications
- Adding fields to existing entities
- Simple endpoint additions
- Bug fixes with small scope

**Use full exploration for:**
- New major features (like SEO codes)
- Multi-service integrations
- Database schema changes affecting multiple tables

Execute a **streamlined 2-phase analysis** for quick understanding and planning.
DO NOT pause between phases unless you need some specific information from the user.

### Phase 1: Core Analysis (2 tasks in parallel using the Task tool)

**Task 1: Architecture & Implementation Quick Scan**
- Identify 2-3 key files that need modification
- Find 1-2 similar existing patterns to follow
- Estimate implementation complexity (simple/medium/complex)
- Note any potential blocking dependencies
- Search for existing similar functionality (services, handlers, repositories)
- Recommend implementation approach following project patterns
- Map database schema needs and migration requirements
- Consider service layer design and factory patterns

**Task 2: API & Testing Quick Plan**
- Identify which existing endpoints need modification vs new ones needed
- Plan 2-3 essential test scenarios
- Note authentication/permission requirements
- Design essential REST API endpoints following project conventions
- Plan request/response schemas and authentication needs
- **For admin functionality**: Consider PostgREST API and Supabase Graph capabilities for admin pages (consumer website does not use these)
- Use Context7 to get Supabase documentation and search for "graph" or "postgrest" when admin features are involved
- Outline integration testing approach using existing test framework
- Consider Swagger documentation requirements

### Phase 2: Planning Summary (1 task)

**Task 3: Understanding Synthesis**
- Consolidate key insights and technical understanding of the feature
- Summarize implementation approach and architectural considerations
- Identify main integration points and dependencies
- Note potential complexity areas or technical challenges
- Prepare comprehensive context for future planning discussions

### Execution Guidelines

1. **Execute phases SEQUENTIALLY** - wait for all tasks in Phase N to complete before starting Phase N+1
2. **Within each phase, tasks run in PARALLEL** - use multiple Task tool calls in single message
3. **Clear phase completion markers** - explicitly state "Phase X Complete" before moving to next phase
4. **Focus on details** - Provide detailed analysis for features
5. **Leverage existing patterns** - Build on established project conventions
6. **Prioritize actionable insights** - Provide concrete next steps
7. **Keep it concise** - Aim for clarity over comprehensive coverage

### Output Format Requirements
Each task should provide:
- **Executive Summary** (1-2 sentences)
- **Key Findings** (bulleted list) 
- **File Paths Referenced** (for verification)
- **Next Steps** (actionable recommendations)

### Expected Deliverables

After completion, provide:

1. **Technical Understanding** - Clear grasp of feature requirements and approach
2. **Key Integration Points** - Critical dependencies and connections  
3. **Complexity Assessment** - High-level technical challenges and considerations
4. **Discussion Context** - Comprehensive background for future planning sessions

Begin focused analysis immediately, starting with Phase 1.