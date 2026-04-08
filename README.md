# Research Toolkit

AI-assisted research workflow for Claude Code. Provides structured project memory, session continuity, and knowledge management.

## Usage

```
/init-research
```

Run this in any project directory to initialize or resume a research workflow.

## What it does

- **New project**: Creates a complete memory system (`docs/`, `.claude/rules/`, session skills), asks about your project, and populates all files
- **Existing project**: Detects existing setup, reads session history, optionally imports external chat history, and fills in any missing pieces

## Features

- **Auto-resume**: Each new session automatically reads project state and recent session history, then briefs you — no command needed
- **Session wrap-up** (`/wrap-up`): Extracts decisions, experiments, references, and insights from the conversation before clearing
- **Chat history import**: Import conversations from Claude Chat / ChatGPT / Gemini via [AI Chat Exporter](https://saveai.net/), with incremental import support
- **Structured knowledge**: Decisions with lifecycle tracking (ACTIVE/SUPERSEDED/REVERTED), experiment logs, literature references, and uncategorized notes

## File structure created

```
project/
  CLAUDE.md                          # Project identity (auto-read by Claude)
  docs/
    context.md                       # Current state — the cross-session bridge
    decisions.md                     # Decision log with reasoning
    experiment_log.md                # Experiment records
    references.md                    # Literature and external references
    notes.md                         # Uncategorized insights
    sessions/                        # Per-session summaries
    sessions/raw/                    # Raw session backups (jsonl)
    topics/                          # Merged topic summaries
  .claude/
    rules/
      experiment.md                  # Experiment SOP
      known_issues.md                # Known pitfalls
      coding.md                      # Coding conventions
    skills/
      session-wrap-up/               # Wrap-up skill (installed per-project)
```

## Workflow

1. Start a session — Claude auto-briefs you
2. Work normally
3. Before ending: `/wrap-up` (or `/wrap-up quick` for fast save)
4. `/clear` to start fresh — next session picks up where you left off

## Documentation

See [onboarding guide](references/onboarding-guide.md) for detailed instructions and FAQ.
