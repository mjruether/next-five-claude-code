# Go Bug Investigation and Resolution

A systematic approach to debugging Go applications with emphasis on web services, database operations, and concurrent processing.

## 1. Quick Issue Classification

**First, determine the issue type to use the right approach:**

### Compilation Issues (Fast Track)
If code won't compile (`go build` or `go run` fails):
1. **Read the error message carefully** - Go's compiler is explicit
2. **Focus on the exact line/column** mentioned in the error
3. **Common compilation fixes**:
   - Missing imports (`goimports -w .`)
   - Type mismatches - check function signatures
   - Undefined variables/functions - check spelling and scope
   - Syntax errors - missing braces, semicolons, etc.
4. **Use Context7** for specific error messages or Go language features

**Skip to Section 4 (Tools) for compilation issues. The investigation below is for runtime problems.**

### Runtime Issues (Full Investigation)
If code compiles but fails during execution, use the full process below.

## 2. Runtime Problem Assessment

### Define the Problem
- **Reproduce the issue**: Create minimal reproduction steps
- **Gather context**: When did it start? What changed recently?
- **Check recent changes**: If something was working before, use `git log --oneline -n 10` and `git diff HEAD~5..HEAD` to see what changed
- **Collect error messages**: Full stack traces, log entries, and error codes
- **Document expected vs actual behavior**

### Environment Investigation
```bash
# Check Go version and environment
go version
go env GOARCH GOOS CGO_ENABLED

# Verify module dependencies
go mod tidy
go list -m all | grep -E "(version|replace)"
```

## 3. Systematic Runtime Debugging

### Step 1: Static Analysis (for runtime issues)
- **Vet analysis**: Run `go vet ./...` to catch common mistakes
- **Linting**: Use `golangci-lint` if configured in project
- **Code review**: Check recent changes for obvious issues

### Step 2: Runtime Investigation
- **Add strategic logging**: Use project's trace package patterns
- **Inspect data flow**: Log input/output at key functions
- **Check nil pointers**: Common source of panics
- **Validate assumptions**: Are your inputs what you expect?

### Step 3: Framework-Specific Issues
Use Context7 frequently for technology-specific guidance:
- **Gin framework**: Middleware, routing, context handling
- **GORM**: Query issues, relationships, transactions
- **PostgreSQL**: Connection pools, query performance, locks
- **Supabase**: Authentication, RLS policies, PostgREST integration

## 4. Common Go Issue Categories

### HTTP/API Issues
- **Request/Response Problems**:
  - Check content-type headers and JSON marshaling
  - Validate request body parsing and struct tags
  - Inspect middleware chain execution order
  - Verify route patterns and parameter extraction

- **Authentication/Authorization**:
  - JWT token validation and parsing
  - Middleware authentication flow
  - Permission validation logic
  - Role-based access control

### Database Issues
- **Connection Problems**:
  - Check connection string and credentials
  - Verify database connectivity and pool settings
  - Look for connection leaks or timeout issues
  - Monitor database connection count

- **Query Issues**:
  - Log actual SQL queries being generated
  - Check for N+1 query problems
  - Validate foreign key relationships
  - Review transaction boundaries and rollback scenarios

### Concurrency Issues
- **Race Conditions**:
  - Use `go build -race` to detect race conditions
  - Check shared memory access patterns
  - Review channel operations and select statements
  - Validate mutex usage and lock ordering

- **Deadlocks**:
  - Look for circular waiting patterns
  - Check database transaction ordering
  - Review goroutine lifecycle management
  - Monitor resource acquisition patterns

### Memory and Performance
- **Memory Leaks**:
  - Use `go tool pprof` for memory profiling
  - Check goroutine leaks with `runtime.NumGoroutine()`
  - Look for unclosed resources (files, connections)
  - Review large slice/map growth patterns

- **Performance Issues**:
  - Profile CPU usage with `go tool pprof`
  - Check for inefficient algorithms or loops
  - Review database query performance
  - Look for blocking operations in critical paths

## 5. Debugging Tools and Techniques

### Built-in Tools
```bash
# Race detection
go build -race
go test -race ./...

# Profiling
go tool pprof http://localhost:6060/debug/pprof/profile
go tool pprof http://localhost:6060/debug/pprof/heap

# Trace analysis
go tool trace trace.out
```

### Third-party Tools
- **Delve debugger**: Interactive debugging with breakpoints
- **GoLand/VS Code**: IDE debugging capabilities
- **Database tools**: Check query execution plans and locks

### Context7 Integration
Use Context7 extensively for:
- **Framework documentation**: Latest Go standard library features
- **Third-party libraries**: GORM, Gin, database drivers
- **Error message explanations**: Framework-specific error patterns
- **Best practices**: Current Go idioms and patterns

## 6. Project-Specific Patterns

### TableTopFAQ Specific
- **Service layer errors**: Check business logic validation
- **Repository patterns**: GORM relationship loading and filtering
- **Queue processing**: PGMQ message handling and worker patterns
- **Authentication flow**: Supabase JWT integration
- **HATEOAS implementation**: Link generation and resource navigation

### Testing Strategy
- **Unit tests**: Test individual functions with mocks
- **Integration tests**: Use project's test helper scripts
- **Database tests**: Verify repository layer behavior
- **HTTP tests**: Test endpoint behavior and response formats

## 7. Resolution and Prevention

### Fix Implementation
- **Minimal changes**: Address root cause, not symptoms
- **Test thoroughly**: Add tests to prevent regression
- **Code review**: Get feedback on the fix approach
- **Documentation**: Update comments and documentation if needed

### Prevention Strategies
- **Static analysis integration**: CI/CD pipeline checks
- **Comprehensive testing**: Unit, integration, and load tests
- **Code reviews**: Peer review for all changes
- **Monitoring**: Add logging and metrics for future debugging

## 8. When to Escalate

- **Complex architectural issues**: May require design review
- **Performance bottlenecks**: May need profiling expertise
- **Database design problems**: May require DBA consultation
- **Security vulnerabilities**: May need security review

Remember: Use Context7 liberally throughout this process to get current, framework-specific guidance for any Go-related errors or patterns you encounter.