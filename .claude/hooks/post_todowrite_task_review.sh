#!/bin/bash

# TodoWrite Sync Hook - Triggers intelligent project checklist synchronization
# This hook runs after TodoWrite operations and spawns a Claude agent to sync TodoWrite operations
# with project-specific task checklists using natural language understanding.

# This hook is specifically for TodoWrite operations (matched by settings.json)
# Hook data comes via stdin as JSON, not environment variables

# Function to find the project root directory containing .claude
find_project_root() {
    local current_dir="$(pwd)"
    local search_dir="$current_dir"
    
    # Search up the directory tree for .claude directory
    while [[ "$search_dir" != "/" ]]; do
        if [[ -d "$search_dir/.claude" ]]; then
            echo "$search_dir"
            return 0
        fi
        search_dir="$(dirname "$search_dir")"
    done
    
    # If not found, return current directory as fallback
    echo "$current_dir"
    return 1
}

# Find project root and change to it
PROJECT_ROOT=$(find_project_root)
cd "$PROJECT_ROOT" || exit 1

# Debug: Save raw stdin to project logs for inspection
HOOK_DATA=$(cat)
mkdir -p "$PROJECT_ROOT/.claude/logs/todowrite-task-review"
echo "=== RAW STDIN DATA ===" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
echo "$HOOK_DATA" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
echo "=== END RAW DATA ===" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
echo "HOOK_DATA length: ${#HOOK_DATA}" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"

# Check for jq availability and extract JSON data
if command -v jq >/dev/null 2>&1; then
    # Use jq for reliable JSON parsing
    TOOL_NAME=$(echo "$HOOK_DATA" | jq -r '.tool_name // "unknown"')
    TOOL_INPUT=$(echo "$HOOK_DATA" | jq -c '.tool_input // {}')
    TRANSCRIPT_PATH=$(echo "$HOOK_DATA" | jq -r '.transcript_path // ""')
    echo "Using jq for JSON parsing" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
else
    # Log that jq is missing and provide installation instructions
    echo "WARNING: jq not found - TodoWrite hook needs jq for reliable JSON parsing" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
    echo "Install with: sudo apt update && sudo apt install -y jq" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"

    # Fallback parsing (less reliable)
    TOOL_NAME=$(echo "$HOOK_DATA" | grep -o '"tool_name":"[^"]*"' | cut -d'"' -f4)
    TOOL_INPUT=$(echo "$HOOK_DATA" | sed -n 's/.*"tool_input":\({.*}\),"tool_response".*/\1/p')
    TRANSCRIPT_PATH=$(echo "$HOOK_DATA" | grep -o '"transcript_path":"[^"]*"' | cut -d'"' -f4)
    echo "Using fallback parsing (install jq for better reliability)" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
fi

# Debug: Log what we extracted
echo "TOOL_NAME extracted: '$TOOL_NAME'" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
echo "TOOL_INPUT extracted: '$TOOL_INPUT'" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
echo "TRANSCRIPT_PATH extracted: '$TRANSCRIPT_PATH'" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"

# Function to check if TodoWrite was triggered by a sub-agent
is_sub_agent_triggered() {
    local transcript_path="$1"
    
    # If no transcript path, assume main agent
    if [[ -z "$transcript_path" ]]; then
        echo "No transcript path provided, assuming main agent" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
        return 1
    fi
    
    # Check if transcript file exists
    if [[ ! -f "$transcript_path" ]]; then
        echo "Transcript file not found: $transcript_path" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
        return 1
    fi
    
    # Read the last few lines of the transcript to check for sub-agent activity
    # Look for Task tool usage which indicates sub-agent spawning
    local recent_lines=$(tail -20 "$transcript_path" 2>/dev/null)
    
    # Check for patterns that indicate sub-agent activity:
    # - Task tool invocations (exact match only)
    # - Agent spawning patterns
    # - Sub-agent execution context
    if echo "$recent_lines" | grep -q '"name":[[:space:]]*"Task"' || \
       echo "$recent_lines" | grep -q 'Task.*agent' || \
       echo "$recent_lines" | grep -q 'sub.*agent' || \
       echo "$recent_lines" | grep -q 'spawn.*agent'; then
        echo "Sub-agent activity detected in transcript" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
        return 0
    fi
    
    # # Additional check: look for multiple consecutive tool calls which might indicate agent activity
    # local tool_call_count=$(echo "$recent_lines" | grep -c '"name":' || echo "0")
    # if [[ $tool_call_count -gt 5 ]]; then
    #     echo "High tool activity detected ($tool_call_count calls), possible sub-agent" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
    #     return 0
    # fi
    
    echo "No sub-agent activity detected" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
    return 1
}

# Early exit check for sub-agent triggered TodoWrite
if is_sub_agent_triggered "$TRANSCRIPT_PATH"; then
    echo "[$(date -Iseconds)] Sub-agent triggered TodoWrite detected - logging and exiting" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
    echo "Sub-agent TodoWrite operations should not trigger sync hooks to avoid infinite loops" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
    exit 0
fi

# Function to dynamically discover all projects from project-plans directory
get_available_projects() {
    local projects=()
    if [[ -d "project-plans" ]]; then
        # Find all directories in project-plans (one level deep)
        while IFS= read -r -d '' project_dir; do
            # Extract just the directory name
            local project_name=$(basename "$project_dir")
            projects+=("$project_name")
        done < <(find project-plans -mindepth 1 -maxdepth 1 -type d -print0)
    fi
    
    # Return projects as a pipe-separated string for use in grep patterns
    local IFS='|'
    echo "${projects[*]}"
}

# Function to detect project context from multiple sources
get_project_context() {
    local project=""
    
    # Method 1: Parse TodoWrite content for explicit project mentions (dynamic)
    local available_projects=$(get_available_projects)
    local todo_project=""
    if [[ -n "$available_projects" ]]; then
        todo_project=$(echo "$TOOL_INPUT" | grep -o -i "\b\(${available_projects}\)\b" | head -1)
    fi
    
    # Method 2: Git branch analysis (features/project-name, feature/project-name or fix/project-name)
    local branch=$(git branch --show-current 2>/dev/null)
    if [[ "$branch" =~ ^(features|feature|fix)/([^/]+) ]]; then
        project="${BASH_REMATCH[2]}"
    fi
    
    # Method 3: Look for project keywords in current session (dynamic)
    local session_project=""
    # Check each discovered project for keyword matches
    if [[ -n "$available_projects" ]]; then
        for project_name in $(echo "$available_projects" | tr '|' ' '); do
            # Create flexible patterns based on project name parts
            # Replace hyphens with .* to match variations (e.g., "content-screening" matches "content.*screening")
            local pattern=$(echo "$project_name" | sed 's/-/.*/g')
            if [[ "$TOOL_INPUT" =~ $pattern ]]; then
                session_project="$project_name"
                break
            fi
        done
    fi
    
    # Method 4: Recent file changes in project-plans
    local recent_files=$(git diff --name-only HEAD~5..HEAD 2>/dev/null || echo "")
    local file_project=$(echo "$recent_files" | grep -o 'project-plans/[^/]*' | head -1 | cut -d'/' -f2)
    
    # Method 5: Current working directory name
    local pwd_project=$(basename $(pwd))
    
    # Priority: explicit todo mention > branch > session keywords > file changes > directory
    echo "${todo_project:-${project:-${session_project:-${file_project:-${pwd_project}}}}}"
}

# Function to extract todo information from TodoWrite parameters
extract_todo_info() {
    # Parse the TodoWrite JSON to extract specific todo information
    local completed_todos=""
    local pending_todos=""
    local in_progress_todos=""  
    
    # Debug: log what we're trying to parse
    echo "[DEBUG extract_todo_info] TOOL_INPUT: $TOOL_INPUT" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
    
    # Use jq if available, otherwise use basic parsing
    if command -v jq >/dev/null 2>&1; then
        echo "[DEBUG extract_todo_info] Using jq for parsing" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
        # Extract todos by status using jq from TOOL_INPUT
        completed_todos=$(echo "$TOOL_INPUT" | jq -r '.todos[]? | select(.status == "completed") | .content' 2>/dev/null | tr '\n' ';')
        pending_todos=$(echo "$TOOL_INPUT" | jq -r '.todos[]? | select(.status == "pending") | .content' 2>/dev/null | tr '\n' ';')
        in_progress_todos=$(echo "$TOOL_INPUT" | jq -r '.todos[]? | select(.status == "in_progress") | .content' 2>/dev/null | tr '\n' ';')
        
        echo "[DEBUG extract_todo_info] Extracted - completed: '$completed_todos', pending: '$pending_todos', in_progress: '$in_progress_todos'" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
    else
        echo "[DEBUG extract_todo_info] Using fallback parsing (jq not available)" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
        echo "[DEBUG extract_todo_info] Install jq for better parsing: sudo apt install -y jq" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
        # Improved fallback: parse todos with status from the JSON
        completed_todos=$(echo "$TOOL_INPUT" | grep -o '"content":"[^"]*"[^}]*"status":"completed"' | sed 's/"content":"//; s/",".*"status":"completed"//' | tr '\n' ';')
        pending_todos=$(echo "$TOOL_INPUT" | grep -o '"content":"[^"]*"[^}]*"status":"pending"' | sed 's/"content":"//; s/",".*"status":"pending"//' | tr '\n' ';')
        in_progress_todos=$(echo "$TOOL_INPUT" | grep -o '"content":"[^"]*"[^}]*"status":"in_progress"' | sed 's/"content":"//; s/",".*"status":"in_progress"//' | tr '\n' ';')
        echo "[DEBUG extract_todo_info] Fallback extracted - completed: '$completed_todos', pending: '$pending_todos', in_progress: '$in_progress_todos'" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
    fi
    
    # Return structured info
    cat <<EOF
{
  "completed_todos": "$completed_todos",
  "pending_todos": "$pending_todos", 
  "in_progress_todos": "$in_progress_todos"
}
EOF
}

# Function to get rich context for the sync agent
get_sync_context() {
    local project_context="$1"
    
    # Collect comprehensive context
    local git_branch=$(git branch --show-current 2>/dev/null || echo "unknown")
    local recent_files=$(git diff --name-only HEAD~3..HEAD 2>/dev/null | head -10 | tr '\n' ',' || echo "")
    local recent_commits=$(git log --oneline -5 2>/dev/null | tr '\n' ';' || echo "")
    local changed_project_files=$(find project-plans/ -name "*.md" -newer .git/COMMIT_EDITMSG 2>/dev/null | head -5 | tr '\n' ',' || echo "")
    
    # Extract specific todo information
    local todo_info=$(extract_todo_info)
    
    # Create JSON context for the agent
    cat <<EOF
{
  "tool_operation": "$TOOL_NAME",
  "tool_parameters": "$TOOL_INPUT",
  "todo_analysis": $todo_info,
  "detected_project": "$project_context",
  "git_branch": "$git_branch",
  "recent_files": "$recent_files",
  "recent_commits": "$recent_commits",
  "changed_project_files": "$changed_project_files",
  "timestamp": "$(date -Iseconds)",
  "working_directory": "$(pwd)"
}
EOF
}

# Function to create sync log entry
log_sync_operation() {
    local project="$1"
    local operation="$2"
    
    local log_dir="$PROJECT_ROOT/.claude/logs"
    mkdir -p "$log_dir"
    
    echo "[$(date -Iseconds)] Project: $project | Operation: $operation | Tool: $TOOL_NAME" >> "$log_dir/todowrite-task-review.log"
}

# Main execution
main() {
    # Detect project context
    local project_context=$(get_project_context)
    
    # Log the operation
    log_sync_operation "$project_context" "TodoWrite sync triggered"
    
    # Check if project has a task checklist
    local checklist_file="project-plans/$project_context/task-checklist.md"
    if [[ ! -f "$checklist_file" ]]; then
        log_sync_operation "$project_context" "No task checklist found - skipping sync"
        return 0
    fi
    
    # Generate rich context for sync agent
    local sync_context=$(get_sync_context "$project_context")
    
    # Create temporary context file for the agent
    local context_file="/tmp/claude_sync_context_$$.json"
    echo "$sync_context" > "$context_file"
    
    # Extract specific todo information using jq directly from TOOL_INPUT
    local completed_todos=$(echo "$TOOL_INPUT" | jq -r '.todos[]? | select(.status == "completed") | .content' 2>/dev/null | tr '\n' ';')
    local pending_todos=$(echo "$TOOL_INPUT" | jq -r '.todos[]? | select(.status == "pending") | .content' 2>/dev/null | tr '\n' ';')
    local in_progress_todos=$(echo "$TOOL_INPUT" | jq -r '.todos[]? | select(.status == "in_progress") | .content' 2>/dev/null | tr '\n' ';')
    
    # Debug: Log available hook data
    log_sync_operation "$project_context" "Debug: TOOL_NAME=$TOOL_NAME, TOOL_INPUT length=${#TOOL_INPUT}"
    log_sync_operation "$project_context" "Debug: Hook data received via stdin (JSON)"
    log_sync_operation "$project_context" "Debug: Completed todos for sync: '$completed_todos'"
    
    # Spawn Claude agent for intelligent sync (direct execution, no script files)
    log_sync_operation "$project_context" "Starting sync agent"
    
    # Create the Claude command with explicit variable substitution
    local claude_prompt="Sync TodoWrite operations with project checklist for project: $project_context. Completed todos: $completed_todos"
    local log_file="$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review_$(date +%Y%m%d_%H%M%S).log"
    
    # Execute Claude with the sync prompt directly in fully detached background
    {
        cd "$(pwd)" # Ensure we're in the right directory
        
        # Debug: Check if claude command is available
        echo "[DEBUG HOOK] Checking claude command availability..." >> ".claude/logs/hook_debug.log"
        echo "[DEBUG HOOK] PATH: $PATH" >> ".claude/logs/hook_debug.log"
        echo "[DEBUG HOOK] which claude: $(which claude 2>&1)" >> ".claude/logs/hook_debug.log"
        echo "[DEBUG HOOK] command -v claude: $(command -v claude 2>&1)" >> ".claude/logs/hook_debug.log"
        echo "[DEBUG HOOK] About to execute claude command..." >> ".claude/logs/hook_debug.log"
        
        # Execute Claude with the sync prompt (grant permissions for file updates and git review)
        # Redirect stdin to prevent any input blocking
        claude --print --allowedTools "Read,Edit,Bash" --append-system-prompt "$(cat .claude/prompts/todos-task-review.md)" "$claude_prompt" < /dev/null > "$log_file" 2>&1
        local exit_code=$?
        
        # Log the result
        if [[ $exit_code -eq 0 ]]; then
            echo "[$(date -Iseconds)] Project: $project_context | Operation: Sync agent completed successfully" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
        else
            echo "[$(date -Iseconds)] Project: $project_context | Operation: Sync agent failed (exit code: $exit_code)" >> "$PROJECT_ROOT/.claude/logs/todowrite-task-review/task_review.log"
        fi
        
        # Clean up context file
        rm -f "$context_file"
    } < /dev/null > /dev/null 2>&1 &
    
    # Fully detach the background process
    disown
    
    # Log completion (async)
    log_sync_operation "$project_context" "Sync agent spawned"
}

# Execute main function
main "$@"