#!/bin/bash

# Hook that runs when Claude is done working on a project
# Triggers an agent to check diagnostics and fix test file compilation issues

echo "🔍 Running post-work diagnostics check..."

# Use Claude Code to run diagnostics and fix test compilation issues
claude_code_cmd="Check diagnostics across the project using getDiagnostics. Focus only on compilation errors in test files (files ending in _test.go). If any test compilation errors are found, fix them by analyzing the errors and making the necessary code changes. Do not modify non-test files unless absolutely required to fix test compilation. Only address compilation errors, not warnings or linting issues."

echo "Launching diagnostic agent..."
echo "$claude_code_cmd" | claude-code --non-interactive

echo "✅ Post-work diagnostics check complete"