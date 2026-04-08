# Experiment execution SOP

## Pre-experiment
1. Clear relevant caches if applicable
2. Verify clean git state: git status
3. Record baseline configuration
4. Check .claude/rules/known_issues.md for relevant pitfalls

## During experiment
5. Record for each run: config params, all metrics, anomalies
6. Use standard metric set defined for this project

## Post-experiment
7. Generate comparison table (markdown)
8. Key finding in one sentence
9. Append to docs/experiment_log.md (use template)
10. Update docs/context.md
11. git add -A && git commit -m "[EXP-NNN] one-line description"
12. If milestone: git tag vX.Y-description

## Failure protocol
- Record the failure with diagnostics
- Check known_issues.md first
- If new issue: diagnose and add to known_issues.md
- Never silently retry — report first
- If >3 failures on same issue: stop and ask user
