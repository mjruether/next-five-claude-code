---
argument-hint: "description of what to document"
---

# Context-Based Documentation Command

## Variables
DESCRIPTION: $ARGUMENTS

## Usage
`/document $ARGUMENTS`

## Description
Create comprehensive documentation for any feature, component, or system based on current context and a description of what to document. This command analyzes the existing codebase to understand the current implementation and generates both product and technical documentation without requiring a pre-existing project plan.

## Documentation Types

### Product Documentation
**Purpose**: Business-focused documentation for stakeholders, product managers, and business users
**Audience**: Non-technical stakeholders, product managers, business analysts, customer support
**Focus**: What the feature does, why it exists, business workflows, user experience, and business value

### Technical Documentation  
**Purpose**: Implementation-focused documentation for developers, architects, and technical maintainers
**Audience**: Developers, technical leads, DevOps engineers, QA engineers
**Focus**: How the feature is implemented, technical architecture, code organization, and maintenance procedures

## Execution Steps

### Step 1: Description Analysis and Clarification
1. **Parse description**: Analyze the provided description to understand what needs to be documented
2. **Identify scope**: Determine if the description refers to:
   - A specific feature or functionality
   - A system component or service
   - An API endpoint or set of endpoints
   - A workflow or business process
   - A technical pattern or architecture
3. **Ask clarifying questions if needed**: If the description is vague or could refer to multiple things, ask specific questions:
   - "Are you referring to the user-facing feature or the backend implementation?"
   - "Which specific component/service should I focus on?"
   - "Do you want documentation for the entire workflow or just a specific part?"
   - "Should I include related features or focus only on [specific aspect]?"

### Step 2: Current Context Analysis
1. **Leverage current context**: Use any files already read or analyzed in the current session
2. **Identify relevant code areas**: Based on the description, determine which parts of the codebase to examine:
   - Database models and migrations
   - Service layer implementations
   - HTTP handlers and API endpoints
   - Frontend components (if applicable)
   - Background jobs and workers
   - Configuration and utilities
3. **Search for related functionality**: Use search tools to find related code, tests, and existing documentation

### Step 3: Implementation Discovery
1. **Read relevant implementation files**: Based on the description and context analysis
2. **Understand workflows**: Analyze service methods, HTTP handlers, API flows, and data transformations
3. **Identify state transitions**: Look for status changes, workflow steps, and process flows
4. **Document integration points**: How the feature integrates with existing systems
5. **Analyze database models**: Review GORM models and repository implementations
6. **Review test implementations**: Check integration tests and service unit tests

### Step 4: Existing Documentation Discovery

**Delegate to Task Agent for Efficient Research**

Use the Task tool to perform existing documentation discovery with focused scope:

**Template for Task Delegation:**
```
Task Description: "Search existing documentation for [DESCRIPTION]"
Task Prompt: "Search the documents/product/ and documents/technical/ directories for existing documentation that might be related to: [INSERT_DESCRIPTION_HERE]. 

Focus on finding:
- Documents covering similar features or functionality
- Related business workflows or technical patterns  
- Overlapping system components or database entities
- Documents that should cross-reference this new documentation

Return ONLY:
- File paths of relevant documents found
- Brief description of why each document is relevant (1-2 sentences max)
- Categorization: 'direct-update-needed', 'cross-reference-needed', or 'related-context'

Do NOT return:
- Full document contents
- Detailed analysis of document contents
- Documents clearly unrelated to the subject

Keep response concise and focused on actionable findings only."
```

**Process Task Results:**
- **Direct updates needed**: Documents requiring content additions/modifications
- **Cross-reference needed**: Documents needing bidirectional links
- **Related context**: Documents providing background for cross-linking

### Step 5: Documentation Generation/Updates

**ALWAYS CREATE BOTH DOCUMENT TYPES**: For every subject, create both product and technical documentation.

#### **If Existing Documentation Found**
1. **Update both document types**: Add new functionality, workflows, and integration points to both product and technical documents
2. **Add cross-references**: Link between related documentation within and across document types
3. **Update workflows**: Modify existing process flows to include new features
4. **Version considerations**: Note what changed and when in both document types

#### **If No Existing Documentation Found**
1. **Create both comprehensive documents**:
   - **Product Documentation**: `documents/product/descriptive-name-of-feature.md`
   - **Technical Documentation**: `documents/technical/descriptive-name-of-feature.md`
   - **File Names**: Use descriptive names that clearly indicate the feature/component scope. Use the most concise name you can that makes it easy to guess the contents from the name. Product and Technical document names do not need to match.
2. **Include all key sections** (see templates below)
3. **Cross-link documents**: Each document should reference its counterpart

### Step 6: Documentation Templates

#### **Product Documentation Template**
```markdown
# [Feature Name] Product Documentation

## Business Overview
[High-level description of the feature, its business value, and purpose]

## Core Functionality
[What the feature does from a user perspective, key capabilities and benefits]

## User Experience
[How users interact with the feature, main workflows, and expected outcomes]

## Key Business Workflows
### [Business Process Name 1]
[Step-by-step business process flow and decision points]

### [Business Process Name 2]
[Step-by-step business process flow and decision points]

## State Management
[Important status changes from a business perspective and what triggers them]

## System Integration
[How this feature connects with existing systems and impacts other business processes]

## Configuration & Controls
[Important business settings, feature flags, and administrative controls]

## Success Metrics
[Key performance indicators and success criteria for this feature]

## Risk & Mitigation
[Potential business risks, dependencies, and mitigation strategies]

## Future Roadmap
[Known limitations, planned enhancements, and strategic considerations]

## Related Documentation
- **Technical Documentation**: [Link to technical documentation]
- **Related Product Documentation**: [Links to other relevant product documentation]
```

#### **Technical Documentation Template**
```markdown
# [Feature Name] Technical Documentation

## Architecture Overview
[High-level technical architecture, design patterns, and system components - include mermaid diagrams]

## Database Schema
[Core entities or tables, key design decisions, key relationships, and schema patterns - list entities and key design decisions, reference migration files for details]

## API Endpoints  
[Endpoint purposes and key behaviors - summarize dual lookup patterns, reference OpenAPI/Swagger docs for complete details]

## Service Layer Architecture
[Service responsibilities, business logic organization, dependencies, and interaction patterns - focus on architectural flow, not method implementations]

## Code Organization
[Key implementation files and architectural patterns - provide file paths for reference, not code listings]

## Integration Points
[Technical integration with existing systems, dependencies, and data flows]

## Configuration
[Key settings and configuration patterns - summarize important settings, reference environment files for complete details]

## Testing Strategy
[Test coverage approach and key test patterns - describe testing philosophy, not complete test implementations]

## Key Implementation Files
[Essential files organized by function - database migrations, services, handlers, utilities with brief descriptions]

## Related Documentation
- **Product Documentation**: [Link to product documentation]
- **Related Technical Documentation**: [Links to other relevant technical documentation]
```

### Step 7: Documentation Quality

#### **Product Documentation Requirements**
- **Business-focused**: Written for project managers, stakeholders, and business users
- **Process-oriented**: Focus on business workflows and user journeys, not technical implementation
- **Impact-aware**: Show how features affect business processes and user experience
- **Strategic**: Include business context, success metrics, and future considerations
- **Accessible**: Avoid technical jargon, use business terminology and clear explanations
- **Visual workflows**: Use mermaid.js diagrams for business process flows, user journeys, and workflow illustrations

#### **Technical Documentation Requirements**  
- **Implementation-focused**: Written for developers who need to understand, maintain, or extend the code
- **Architecture-oriented**: Focus on system design, code organization, and technical patterns
- **Reference-based**: Include specific file paths and key entity names, but avoid duplicating full code blocks
- **Maintenance-aware**: Include debugging guides, testing procedures, and operational concerns
- **Comprehensive**: Cover all technical aspects including security, performance, and deployment
- **Visual documentation**: Create flow charts, sequence diagrams, or ERDs as needed using mermaid.js to illustrate technical architecture and data flows

#### **Technical Documentation Anti-Patterns (Avoid)**
- **Code Duplication**: Don't copy-paste large code blocks that exist in the codebase
- **Full SQL Schemas**: Reference migration files instead of reproducing entire table definitions
- **Complete Field Lists**: Mention only fields relevant to architectural decisions or design concepts
- **Exhaustive Function Signatures**: Use pseudocode to illustrate flow, not full implementation
- **Detailed Configuration**: Reference environment files rather than listing all variables
- **Verbose Code Examples**: Show concepts, not complete implementations
- **Implementation Details**: Focus on what/why, not how (code shows how)

#### **Technical Documentation Best Practices**
- **Core Concepts First**: Lead with entities, relationships, and key architectural patterns
- **Essential Information Only**: Include details only when they convey specific meaning or decisions
- **File References**: Provide specific file paths for readers to find the actual implementation
- **Condensed Examples**: Use minimal code snippets to illustrate key concepts only
- **Logical**: Use simplified code-like syntax (pseudocode) or mermaid.js to show important logic flows
- **Entity Names**: Mention key database tables, service classes, and interfaces by name
- **Design Decisions**: Focus on "why" decisions were made, not just "what" was implemented
- **Pattern Documentation**: Emphasize architectural patterns and flows over implementation specifics
- **Conceptual Flow**: Show how components interact rather than complete method implementations

#### **Visual Documentation Requirements (Highly Encouraged)**
- **Architecture Diagrams**: Use mermaid.js flowcharts to show service interactions and data flows
- **Sequence Diagrams**: Illustrate request/response flows and temporal interactions between components
- **Entity Relationship Diagrams (ERDs)**: Show database relationships and key constraints instead of full CREATE TABLE statements
- **State Diagrams**: Document state transitions and workflow progressions
- **Component Diagrams**: Visualize system boundaries, dependencies, and integration points
- **Flow Charts**: Express complex business logic and decision trees visually

### Step 8: Git Integration and Commit

#### **Documentation Commit Process**
```bash
# Add all documentation files (new and updated)
git add documents/

# Commit with descriptive message
git commit -m "Add/update [FEATURE] documentation

- Product documentation: business workflows and user experience
- Technical documentation: architecture and implementation details  
- Cross-references between product and technical documentation
- Ready for stakeholders and development team"
```

1. **Add documentation files to git**: Stage all created or updated documentation files
2. **Create commit**: Commit with message "Add/update [FEATURE] documentation"
3. **Confirm commit**: Verify both product and technical documentation have been committed
4. **Complete workflow**: Both documentation types are now complete and committed

## Important Notes
- **Context-driven approach**: Leverages current session context and codebase analysis
- **Clarification-first**: Asks questions when description is ambiguous
- **Dual documentation approach**: Always creates both product and technical documentation
- **Audience-specific content**: Tailors content to each document type's intended audience
- **Cross-linking essential**: Ensures product and technical docs reference each other
- **Current state focus**: Documents what exists now, not what was planned

## Command Output
The documentation command will:
1. **Clarify scope**: Ask questions if the description needs clarification
2. **Analyze current context**: Use existing session context and search for relevant code
3. **Create/update both document types**: Generate comprehensive product and technical documentation
4. **Establish cross-references**: Link between product and technical documentation
5. **Report documentation created**: List all documentation files and links created
6. **Commit documentation**: Add both document types to git with descriptive commit
7. **Provide maintenance guidance**: Suggest ongoing documentation needs for both document types