#!/bin/bash
# Session wrap-up completion prompt
# Called after all files have been updated and committed

# Step 1: Backup current session jsonl
mkdir -p docs/sessions/raw
TIMESTAMP=$(date +%Y-%m-%d_%H%M%S)

# Derive project hash from current directory to match the correct project
PROJECT_DIR=$(pwd)
# Claude Code stores projects under a hash of the project path
# Try to find the matching project directory
PROJECT_HASH=""
for dir in ~/.claude/projects/*/; do
    if [ -f "${dir}CLAUDE.md" ] || [ -d "${dir}sessions" ]; then
        # Check if this project dir name matches current project
        DIRNAME=$(basename "$dir")
        PROJECT_HASH="$DIRNAME"
    fi
done

# Try project-specific path first, then fall back to most recent
LATEST_JSONL=""
if [ -n "$PROJECT_HASH" ]; then
    LATEST_JSONL=$(ls -t ~/.claude/projects/"$PROJECT_HASH"/sessions/*.jsonl 2>/dev/null | head -1)
    if [ -z "$LATEST_JSONL" ]; then
        LATEST_JSONL=$(ls -t ~/.claude/projects/"$PROJECT_HASH"/*.jsonl 2>/dev/null | head -1)
    fi
fi

# Fallback: most recent jsonl across all projects
if [ -z "$LATEST_JSONL" ]; then
    LATEST_JSONL=$(ls -t ~/.claude/projects/*/sessions/*.jsonl 2>/dev/null | head -1)
fi
if [ -z "$LATEST_JSONL" ]; then
    LATEST_JSONL=$(ls -t ~/.claude/projects/*/*.jsonl 2>/dev/null | head -1)
fi

JSONL_STATUS=""
if [ -n "$LATEST_JSONL" ]; then
    DEST="docs/sessions/raw/${TIMESTAMP}_session.jsonl"
    cp "$LATEST_JSONL" "$DEST"
    JSONL_STATUS="  Session log: $DEST"
else
    JSONL_STATUS="  Session log: (not found, manual backup recommended)"
fi

# Step 2: Display completion summary
echo ""
echo "============================================"
echo "  Session wrap-up complete"
echo "============================================"
echo ""

if [ -n "$1" ]; then
    echo "  Git commit: $1"
fi

echo "$JSONL_STATUS"
echo ""
echo "  All memory files have been updated."
echo "  A new session will restore full context"
echo "  from docs/context.md and docs/decisions.md."
echo ""
echo "--------------------------------------------"
echo ""
read -p "  Press Enter when ready to clear session... "
echo ""
echo "  Please type:  /clear"
echo ""
