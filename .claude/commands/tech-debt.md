---
argument-hint: "description"
---

# Tech Debt Documentation Command

## Variables
DESCRIPTION: $ARGUMENTS

## Description
Analyzes a tech debt issue and creates structured documentation in the `documents/tech-debt/` directory. Uses current conversation context to provide comprehensive analysis including troubleshooting history and potential solutions.

## Usage
`/tech-debt $ARGUMENTS`

## Execution Steps

### Step 1: Analysis
1. **Issue Analysis**: Use the tech-debt-analyzer agent to analyze the provided description
2. **Context Integration**: Include all relevant conversation context, code examples, and system information
3. **Priority Classification**: Determine if the issue is critical, medium, or low priority

### Step 2: Documentation Generation
1. **Create structured documentation** using the tech debt template
2. **Generate filename** using kebab-case from key terms in the description
3. **Place in appropriate priority directory**: documents/tech-debt/{critical|medium|low}/

### Step 3: File Creation
1. **Write documentation file** to the appropriate directory
2. **Confirm creation** and provide file path to user

## Arguments

- `description` (required): Brief description of the tech debt issue or concern

## Priority Classification

The command will classify issues into one of three priority levels:

- **critical/**: MUST BE ADDRESSED BEFORE DEPLOYMENT
- **medium/**: Fast follow items that should be addressed soon
- **low/**: Items that can be picked up some other time

## Template Structure

Each tech debt item includes:

- **Issue Description**: Clear summary of the problem
- **Context & Background**: What led to this issue
- **Current Impact**: How it affects the system today
- **Troubleshooting History**: Known investigation and attempted fixes
- **Proposed Solutions**: Potential approaches to resolve the issue
- **Implementation Notes**: Technical considerations for fixes
- **Related Issues**: Links to other tech debt or issues

## Examples

```bash
# Create critical tech debt item
/tech-debt Database connection pooling causing memory leaks in production

# Create performance-related tech debt
/tech-debt Frontend bundle size has grown to 2MB affecting load times

# Create architectural tech debt
/tech-debt Service layer mixing business logic with data access patterns
```

## File Naming

Files are created with kebab-case naming:
- `documents/tech-debt/critical/database-connection-pooling.md`
- `documents/tech-debt/medium/frontend-bundle-size.md`
- `documents/tech-debt/low/service-layer-architecture.md`