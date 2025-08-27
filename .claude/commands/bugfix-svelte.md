# Svelte Bug Investigation and Resolution

A systematic approach to debugging Svelte applications with emphasis on component lifecycle, reactivity, and build tooling.

## 1. Quick Issue Classification

**First, determine the issue type to use the right approach:**

### Build/Compilation Issues (Fast Track)
If code won't compile (`npm run build` or `npm run dev` fails):
1. **Read the error message carefully** - Svelte and Vite provide clear errors
2. **Focus on the exact file and line** mentioned in the error
3. **Common compilation fixes**:
   - TypeScript errors: Run `npm run check` for detailed messages
   - Missing imports: Check import paths and package installations
   - Syntax errors: Missing closing tags, incorrect Svelte syntax
   - Build configuration: Check `vite.config.js` and `svelte.config.js`
4. **Use Context7** for specific Svelte syntax or SvelteKit configuration issues

**Skip to Section 5 (Tools) for build/compilation issues. The investigation below is for runtime problems.**

### Runtime Issues (Full Investigation)
If code builds but fails during execution, use the full process below.

## 2. Runtime Problem Assessment

### Define the Problem
- **Reproduce the issue**: Create minimal component reproduction
- **Identify scope**: Component-level, store-level, or browser-level issue?
- **Check recent changes**: If something was working before, use `git log --oneline -n 10` and `git diff HEAD~5..HEAD` to see what changed
- **Browser dev tools**: Check console errors, network issues, and performance
- **Document expected vs actual behavior**

### Environment Investigation
```bash
# Check Svelte and build tool versions
npm list svelte @sveltejs/kit vite
node --version
npm --version

# Check for dependency conflicts
npm ls --depth=0
npm outdated
```

## 3. Systematic Runtime Debugging

### Step 1: Component-Level Debugging
- **Add console.log statements**: Track variable changes and function calls
- **Use Svelte DevTools**: Browser extension for component inspection
- **Check component props**: Verify prop types and default values
- **Inspect reactive statements**: Log `$:` reactive block executions

### Step 2: Framework-Specific Investigation
Use Context7 frequently for technology-specific guidance:
- **SvelteKit**: Routing, loading functions, server-side rendering
- **Vite**: Build configuration, HMR issues, plugin conflicts
- **Svelte stores**: Writable, readable, and derived store behaviors
- **Component lifecycle**: onMount, beforeUpdate, afterUpdate hooks

## 4. Common Svelte Issue Categories

### Reactivity Issues
- **Missing reactivity**:
  - Check if assignments trigger updates (`obj = obj` pattern)
  - Verify array/object mutation patterns
  - Look for missing `$:` reactive declarations
  - Check store subscriptions and auto-subscriptions

- **Excessive reactivity**:
  - Identify unnecessary reactive statements
  - Check for infinite reactive loops
  - Review component re-render triggers
  - Optimize expensive computed values

### Component Lifecycle Problems
- **Mount/unmount issues**:
  - Check `onMount` cleanup with return functions
  - Verify `onDestroy` cleanup for subscriptions
  - Look for memory leaks in event listeners
  - Review component creation/destruction timing

- **Update cycle issues**:
  - Check `beforeUpdate` and `afterUpdate` usage
  - Verify DOM manipulation timing
  - Look for state updates during render
  - Review component update dependencies

### Binding and Event Issues
- **Two-way binding problems**:
  - Check `bind:` syntax and valid binding targets
  - Verify custom component prop binding
  - Look for binding conflicts with reactive statements
  - Review form input binding patterns

- **Event handling issues**:
  - Check event handler syntax (`on:click`)
  - Verify event modifier usage (`preventDefault`, `stopPropagation`)
  - Look for custom event dispatch/handling
  - Review component event forwarding

### Store-Related Issues
- **Store subscription problems**:
  - Check manual vs auto-subscription (`$store` vs `store.subscribe`)
  - Verify store unsubscription to prevent memory leaks
  - Look for store update timing issues
  - Review derived store dependencies

- **State management issues**:
  - Check store initialization and default values
  - Verify store update patterns (`update` vs `set`)
  - Look for race conditions in async store updates
  - Review cross-component state sharing

### Build and Development Issues
- **Vite/build problems**:
  - Check Vite configuration and plugins
  - Look for module resolution issues
  - Verify static asset handling
  - Review environment variable usage

- **HMR (Hot Module Reload) issues**:
  - Check for HMR-incompatible patterns
  - Look for state preservation problems
  - Verify component hot-reload behavior
  - Review CSS and style hot-reload

## 5. Debugging Tools and Techniques

### Browser DevTools
```javascript
// Component debugging in browser console
document.querySelectorAll('[data-svelte-h]')  // Find Svelte components
$0.$capture_state && $0.$capture_state()      // Inspect component state
```

### Svelte DevTools
- **Component tree**: Inspect component hierarchy and props
- **Store values**: Monitor store state changes
- **Event tracking**: Follow event propagation
- **Performance profiling**: Identify render bottlenecks

### Development Tools
- **svelte-check**: TypeScript and Svelte syntax checking
- **Svelte inspector**: VS Code extension for component analysis
- **Browser console**: Strategic logging in reactive statements

### Context7 Integration
Use Context7 extensively for:
- **SvelteKit documentation**: Latest routing and SSR patterns
- **Svelte API reference**: Component lifecycle and store APIs
- **Build tool guidance**: Vite, Rollup, and bundler-specific issues
- **Third-party library integration**: Component library compatibility

## 6. SvelteKit-Specific Debugging

### Routing Issues
- **Page not found**: Check file-based routing structure
- **Loading states**: Debug `load` function execution and errors
- **Server-side issues**: Check SSR vs client-side behavior
- **Route parameters**: Verify parameter parsing and validation

### Data Loading
- **Load function errors**: Check server/client load function execution
- **Data fetching**: Review API calls and error handling
- **Hydration mismatches**: Compare server vs client rendered content
- **Form actions**: Debug form submission and validation

## 7. Performance Debugging

### Render Performance
- **Component re-renders**: Use Svelte DevTools to track updates
- **Large lists**: Check for key usage and virtual scrolling needs
- **Expensive computations**: Move to web workers if needed
- **Bundle size**: Analyze bundle and identify large dependencies

### Memory Issues
- **Store subscriptions**: Ensure proper cleanup in `onDestroy`
- **Event listeners**: Remove listeners when components unmount
- **DOM references**: Clear references to prevent memory leaks
- **Interval/timeout cleanup**: Clear timers in component cleanup

## 8. Testing and Resolution

### Testing Strategy
- **Unit tests**: Test component logic with `@testing-library/svelte`
- **Integration tests**: Test component interactions and stores
- **E2E tests**: Test full user workflows with Playwright
- **Visual regression**: Screenshot testing for UI changes

### Fix Implementation
- **Minimal changes**: Target the root cause, not symptoms
- **Test thoroughly**: Add tests to prevent regression
- **Performance impact**: Measure before/after performance
- **Documentation**: Update component documentation if needed

## 9. Common Anti-patterns to Avoid

### Reactivity Anti-patterns
- **Direct array/object mutation**: Use immutable update patterns
- **Missing reactive declarations**: Don't forget `$:` for computed values
- **Reactive statement dependencies**: Be explicit about dependencies
- **Store mutations**: Always use store methods (`set`, `update`)

### Component Design Anti-patterns
- **God components**: Break down large components
- **Prop drilling**: Use stores or context for deep state
- **Side effects in reactive statements**: Keep side effects in lifecycle hooks
- **DOM manipulation**: Use Svelte's built-in DOM binding instead

## 10. When to Escalate

- **Complex build configuration**: May need bundler expertise
- **Performance bottlenecks**: May require profiling specialists
- **Browser compatibility**: May need cross-browser testing
- **Third-party integration**: May need library-specific knowledge

Remember: Use Context7 liberally throughout this process to get current, Svelte-specific guidance for any framework errors, patterns, or best practices you encounter.