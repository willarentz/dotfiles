#!/bin/bash

# Read JSON input from stdin
input=$(cat)

# Extract values from JSON
model=$(echo "$input" | jq -r '.model.display_name // "Claude"')
project_dir=$(echo "$input" | jq -r '.workspace.project_dir // .workspace.current_dir // .cwd')
project_name=$(basename "$project_dir")

# Get git branch if in a git repo (skip optional locks to avoid delays)
git_branch=""
if git -C "$project_dir" rev-parse --git-dir > /dev/null 2>&1; then
  git_branch=$(git -C "$project_dir" -c core.fileMode=false rev-parse --abbrev-ref HEAD 2>/dev/null)
fi

# Calculate context window usage
usage=$(echo "$input" | jq '.context_window.current_usage')
if [ "$usage" != "null" ]; then
  current=$(echo "$usage" | jq '.input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens')
  size=$(echo "$input" | jq '.context_window.context_window_size')
  if [ "$current" != "null" ] && [ "$size" != "null" ] && [ "$size" -gt 0 ]; then
    pct=$((current * 100 / size))

    # Create progress bar (20 characters wide)
    filled=$((pct / 5))
    empty=$((20 - filled))
    bar=$(printf "%${filled}s" | tr ' ' '█')
    bar="$bar$(printf "%${empty}s" | tr ' ' '░')"

    # Format tokens (e.g., "25.3K/200K")
    if [ "$current" -ge 1000 ]; then
      current_display=$(awk "BEGIN {printf \"%.1fK\", $current/1000}")
    else
      current_display="$current"
    fi

    if [ "$size" -ge 1000 ]; then
      size_display=$(awk "BEGIN {printf \"%.0fK\", $size/1000}")
    else
      size_display="$size"
    fi

    # Output: Model | Progress bar | Percentage | Tokens | Git branch | Project name
    printf "\033[36m%s\033[0m | %s | \033[33m%3d%%\033[0m | \033[35m%s/%s\033[0m" \
      "$model" "$bar" "$pct" "$current_display" "$size_display"

    if [ -n "$git_branch" ]; then
      printf " | \033[32m%s\033[0m" "$git_branch"
    fi

    printf " | \033[34m%s\033[0m" "$project_name"
  else
    # No context usage available yet
    printf "\033[36m%s\033[0m | \033[90m%-20s\033[0m | \033[33m  0%%\033[0m | \033[35m0/0\033[0m" \
      "$model" "░░░░░░░░░░░░░░░░░░░░"

    if [ -n "$git_branch" ]; then
      printf " | \033[32m%s\033[0m" "$git_branch"
    fi

    printf " | \033[34m%s\033[0m" "$project_name"
  fi
else
  # No context window data
  printf "\033[36m%s\033[0m | \033[90m%-20s\033[0m | \033[33m  0%%\033[0m | \033[35m0/0\033[0m" \
    "$model" "░░░░░░░░░░░░░░░░░░░░"

  if [ -n "$git_branch" ]; then
    printf " | \033[32m%s\033[0m" "$git_branch"
  fi

  printf " | \033[34m%s\033[0m" "$project_name"
fi
