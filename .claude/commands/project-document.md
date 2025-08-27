---
argument-hint: "project-name"
---

# Project Documentation Command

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
`/project-document $ARGUMENTS`

## Description
Create or update both product and technical documentation for a project plan by analyzing the implementation and generating comprehensive documentation that captures business requirements, technical implementation, and key functionality for stakeholders and future developers.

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

### Step 1: Project Plan Discovery
1. **Search project-plans directory**: Look in `project-plans/` for directories matching or similar to `PROJECT_NAME`
2. **Fuzzy matching**: If exact match not found, look for similar names (partial matches, hyphen variations, etc.)
3. **Validation**: If no related project plan found, inform user and exit
4. **Confirmation**: If multiple potential matches found, list them for user confirmation

### Step 2: Project Plan Analysis
1. **Read all plan files**: Load all files from the identified project plan directory
   - `project-plan.md` - Implementation details and architecture
   - `task-checklist.md` - Implementation tasks and phases
   - Any other documentation files in the project directory
2. **Extract key information**:
   - **Project description summary** for Task delegation (2-3 sentences describing what the project does)
   - Core functionality and features
   - Database schema changes (migrations in `supabase/migrations/`)
   - API endpoints and workflows (HTTP handlers)
   - Service interactions and dependencies
   - Key architectural decisions
   - Service patterns and factory implementations
   - **IMPORTANT**: Project plans can evolve and have artifacts talking about the original plan. Focus on what IS rather than what was planned.

### Step 3: Implementation Analysis
1. **Read implemented code**: Based on files mentioned in the project plan, read actual implementation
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
Task Description: "Search existing documentation for [PROJECT_NAME]"
Task Prompt: "Search the documents/product/ and documents/technical/ directories for existing documentation that might be related to: [INSERT_PROJECT_DESCRIPTION_SUMMARY_HERE]. 

Focus on finding:
- Documents covering similar features or functionality
- Related business workflows or technical patterns  
- Overlapping system components or database entities
- Documents that should cross-reference this new feature

Return ONLY:
- File paths of relevant documents found
- Brief description of why each document is relevant (1-2 sentences max)
- Categorization: 'direct-update-needed', 'cross-reference-needed', or 'related-context'

Do NOT return:
- Full document contents
- Detailed analysis of document contents
- Documents clearly unrelated to the project

Keep response concise and focused on actionable findings only."
```

**Instructions**: Replace `[INSERT_PROJECT_DESCRIPTION_SUMMARY_HERE]` with the 2-3 sentence project summary extracted from Step 2.

**Process Task Results:**
- **Direct updates needed**: Documents requiring content additions/modifications
- **Cross-reference needed**: Documents needing bidirectional links
- **Related context**: Documents providing background for cross-linking

### Step 5: Documentation Generation/Updates

**ALWAYS CREATE BOTH DOCUMENT TYPES**: For every project, create both product and technical documentation.

#### **If Existing Documentation Found**
1. **Update both document types**: Add new functionality, workflows, and integration points to both product and technical documents
2. **Add cross-references**: Link between related documentation within and across document types
3. **Update workflows**: Modify existing process flows to include new features
4. **Version considerations**: Note what changed and when in both document types

#### **If No Existing Documentation Found**
1. **Create both comprehensive documents**:
   - **Product Documentation**: `documents/product/descriptive-name-of-project-or-feature.md`
   - **Technical Documentation**: `documents/technical/descriptive-name-of-project-or-feature.md`
   - **File Names**: Use descriptive names that clearly indicate the feature/project scope.  Use the most consice name you can that makes it easy to guess the contents from the name.  Product and Techinical document names do not need to match.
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
- **Project Plans**: DO NOT link to the project plans in `project-plans/`.  They are being replaced by these new documents and will be deleted.
```

#### **Existing Document Updates**
- **Add new sections** where appropriate
- **Update existing workflows** to include new steps
- **Add cross-references** to related features
- **Update integration diagrams** or process flows
- **Add troubleshooting sections** for new functionality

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

**Why Visual Documentation Matters**:
- **Faster Understanding**: Diagrams convey complex relationships more effectively than text
- **Architecture Communication**: Visual representations help both technical and non-technical stakeholders
- **Design Validation**: Creating diagrams often reveals design inconsistencies or improvements
- **Maintenance Aid**: Visual documentation helps developers understand system structure quickly

#### **Cross-Reference Integration**
- **Bidirectional links**: If Document A references Document B, ensure Document B references Document A
- **Business process connections**: Show how processes in different documents connect
- **Feature dependency mapping**: Document which features depend on others from a business perspective
- **User journey mapping**: Show how different features work together in user workflows

### Step 8: Git Integration and Commit

#### **Git Configuration**
1. **Get user name for git author**: Ask user "What is your name for git commits?" if not already established
2. **Configure git author**: Set git author to "[user-name] + Claude Code" format using `git config user.name "[user-name] + Claude Code"`

#### **Documentation Commit Process**
```bash
# Add all documentation files (new and updated)
git add documents/

# Commit with descriptive message
git commit -m "Add/update PROJECT_NAME documentation

- Product documentation: business workflows and user experience
- Technical documentation: architecture and implementation details  
- Cross-references between product and technical documentation
- Ready for stakeholders and development team"
```

3. **Add documentation files to git**: Stage all created or updated documentation files
4. **Create commit**: Commit with message "Add/update PROJECT_NAME documentation"
5. **Confirm commit**: Verify both product and technical documentation have been committed
6. **Complete workflow**: Both documentation types are now complete and committed

## Important Notes
- **Dual documentation approach**: Always create both product and technical documentation
- **Audience-specific content**: Tailor content to each document type's intended audience
- **Cross-linking essential**: Ensure product and technical docs reference each other
- **Comprehensive coverage**: Product docs focus on business value, technical docs focus on implementation
- **Integration perspective**: Consider how the feature fits into both business processes and technical architecture

## Prerequisites Check
Before running documentation:
- [ ] Project plan exists in `project-plans/` directory
- [ ] Implementation has been completed (or substantially completed)
- [ ] Key functionality is working and testable

## Documentation Scope

### **Product Documentation Areas**
- **Business functionality**: What it does and why from a business perspective
- **User workflows**: Step-by-step business processes and user journeys
- **Business integration**: How it connects with existing business processes
- **User experience**: How users interact with the feature
- **Status management**: Important business state changes and triggers
- **Business controls**: Settings and administrative features
- **Success measurement**: Key metrics and performance indicators
- **Strategic planning**: Current limitations, growth opportunities, scaling considerations

### **Technical Documentation Areas**
- **Architecture**: System design, patterns, and component organization
- **Implementation details**: Code structure, key files, and technical patterns
- **Database design**: Schema, relationships, and data management
- **API documentation**: Endpoints, request/response formats, and integration
- **Security implementation**: Authentication, authorization, and data protection
- **Testing approach**: Test coverage, patterns, and maintenance procedures
- **Operations**: Deployment, monitoring, debugging, and troubleshooting
- **Technical roadmap**: Known limitations, technical debt, and future improvements

### **Cross-Documentation Integration**
- **Bidirectional references**: Product and technical docs link to each other
- **Workflow mapping**: Business processes mapped to technical implementation
- **Feature dependencies**: Both business and technical dependency documentation
- **End-to-end traceability**: From business requirement through technical implementation

## Command Output
The documentation command will:
1. **Identify related project plan**: Confirm which project is being documented
2. **Analyze implementation**: Understand what was actually built
3. **Create/update both document types**: Generate comprehensive product and technical documentation
4. **Establish cross-references**: Link between product and technical documentation
5. **Report documentation created**: List all documentation files and links created
6. **Commit documentation**: Add both document types to git with descriptive commit
7. **Provide maintenance guidance**: Suggest ongoing documentation needs for both document types