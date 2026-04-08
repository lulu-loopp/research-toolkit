---
name: init-research
description: >
  Initialize AI-assisted research workflow in current project.
  Use when starting a new research project or adding research workflow
  to an existing project. Triggers on: "init research", "初始化研究",
  "setup research workflow", or /init-research.
disable-model-invocation: true
---

# Init Research Workflow

Initialize a complete AI-assisted research workflow in the current project directory.

## Step 1: Detect mode

Check if `docs/context.md` exists in the current project directory.

- If it exists → **Existing project mode** (go to Step 3)
- If it does not exist → **New project mode** (go to Step 2)

## Step 2: New project mode

### 2a. Create directory structure

Create these directories (skip any that already exist):

```
.claude/rules/
.claude/skills/session-wrap-up/scripts/
docs/sessions/raw/
docs/topics/
```

### 2b. Copy template files

The templates are located in this skill's directory at `~/.claude/skills/research-toolkit/templates/`. Copy them to the project:

| Source (relative to skill templates/) | Destination (relative to project root) |
|---------------------------------------|----------------------------------------|
| `CLAUDE.md.template` | `./CLAUDE.md` |
| `rules/experiment.md` | `.claude/rules/experiment.md` |
| `rules/known_issues.md` | `.claude/rules/known_issues.md` |
| `rules/coding.md` | `.claude/rules/coding.md` |
| `docs/context.md.template` | `docs/context.md` |
| `docs/decisions.md.template` | `docs/decisions.md` |
| `docs/decisions_archive.md.template` | `docs/decisions_archive.md` |
| `docs/experiment_log.md.template` | `docs/experiment_log.md` |
| `docs/experiment_archive.md.template` | `docs/experiment_archive.md` |
| `docs/references.md.template` | `docs/references.md` |
| `docs/notes.md.template` | `docs/notes.md` |
| `docs/user_preferences.md.template` | `docs/user_preferences.md` |
| `docs/progress_report.md.template` | `docs/progress_report.md` |
| `skills/session-wrap-up/SKILL.md` | `.claude/skills/session-wrap-up/SKILL.md` |
| `skills/session-wrap-up/scripts/wrap-complete.sh` | `.claude/skills/session-wrap-up/scripts/wrap-complete.sh` |

For each file: read the template content, then write it to the destination. Remove the `.template` suffix where applicable. **Do not overwrite** any file that already exists.

### 2c. Ask for project description

Ask the user:

> 请描述你的研究项目（目标、方法、当前阶段）。我会用这些信息填充 context.md 和 CLAUDE.md。

### 2d. Follow-up questions (only if needed)

Based on the user's description, if key information is missing, proactively ask what you consider important but don't yet know. Common directions include (but are not limited to):
- 项目使用什么编程语言和框架？
- 实验的标准指标是什么？
- 是否有已知的技术坑或限制？
- 当前阶段的优先级是什么？
- 有没有已经参考的论文或文献？
- 项目的预期产出是什么（论文、工具、原型）？
- 有没有相关的已有代码或数据集？

You may also ask questions beyond this list if you judge the information necessary for correctly initializing the memory system. But keep each round to **3–4 questions max** — ask, wait for the answer, then decide whether further follow-up is needed.

If the user's description is already sufficiently detailed, skip straight to filling files.

### 2e. Fill in project-specific content

Based on the user's response (and follow-up answers if any):

1. **CLAUDE.md**: Replace `[PROJECT_NAME]` with the project name
2. **docs/context.md**: Fill in:
   - "Current configuration" with project setup details
   - "Todo" with initial tasks derived from the project description
   - "Open questions" with initial research questions
   - Update the date in "Last updated"
3. **docs/context.md "Recent work"**: Set first entry to `[today's date] Project initialized with research workflow`
4. If user provided experiment metrics → update `experiment.md` SOP with project-specific metric set
5. If user provided known issues → populate `.claude/rules/known_issues.md`
6. If user provided references → populate `docs/references.md` with REF-001, REF-002, etc.

### 2g. Scan existing code (if present)

If the project directory already contains code (check for `src/`, `lib/`, `*.py`, `*.jl`, `*.m`, `*.R`, `Cargo.toml`, `package.json`, `pyproject.toml`, or similar):

1. Scan the code structure briefly
2. Fill `.claude/rules/coding.md` with:
   - Primary language(s) detected
   - Code style conventions inferred from existing code (indentation, naming, etc.)
   - Key frameworks or libraries in use
3. Add project structure description to `docs/context.md`

### 2h. Report

List all files created, grouped by category:
- Project config: `CLAUDE.md`
- Rules: `.claude/rules/*`
- Docs: `docs/*`
- Skills: `.claude/skills/*`
- Directories: list empty directories created

### 2i. Explain workflow

After the report, briefly explain to the user how the research workflow works:

> **工作流简介：**
> - 正常使用 Claude Code 工作即可，重要信息会记录在 `docs/` 下的各文件中
> - 每次新 session 启动时，Claude 会自动读取项目状态并汇报（不需要手动操作）
> - 当 context 接近 50% 或要结束工作时，使用 `/wrap-up` 保存本次 session 的所有重要信息
> - `/wrap-up quick` 可以快速保存，只更新 context.md 和实验日志

## Step 3: Existing project mode

### 3a. Create missing infrastructure

Check and create the following directories and files. **Never overwrite existing files** — only create what's missing. Copy from `~/.claude/skills/research-toolkit/templates/` for each missing file.

Directories:
- `.claude/rules/`
- `.claude/skills/session-wrap-up/scripts/`
- `docs/sessions/raw/`
- `docs/topics/`

Files (same mapping table as Step 2b):
- `.claude/rules/experiment.md`, `known_issues.md`, `coding.md`
- `.claude/skills/session-wrap-up/SKILL.md` + `scripts/wrap-complete.sh`
- `docs/context.md`, `decisions.md`, `decisions_archive.md`
- `docs/experiment_log.md`, `experiment_archive.md`
- `docs/references.md`, `notes.md`, `user_preferences.md`, `progress_report.md`
- `CLAUDE.md`

### 3b. Read existing session history (if available)

If `docs/sessions/` contains `.md` session summary files (from previous wrap-ups):

1. Read all session summaries (or the most recent 10 if there are many)
2. Build a timeline: what was done across sessions, key decisions, unresolved threads
3. Present a brief summary to the user:

> **已有 session 历史（共 N 个 session）：**
> - [时间线摘要：最近做了什么]
> - [关键决策和方向]
> - [未完成的线索]

This provides context before asking about additional imports.

### 3c. Ask about chat history import

Ask the user, with clear instructions:

> 是否有之前和 Claude Chat / ChatGPT / 其他 AI 的对话记录要导入？
>
> **导入方法：**
> 1. 安装浏览器扩展 [AI Chat Exporter](https://saveai.net/) （支持 Claude / ChatGPT / Gemini）
> 2. 打开要导出的对话，点击扩展图标，选择导出为 Markdown
> 3. 把导出的 .md 文件放到项目的 `tmp/chat_exports/` 目录下
> 4. 告诉我"已放好"
>
> 可以一次放多个文件。如果没有要导入的，说"跳过"。

Wait for user response. Then proceed to Step 3d or 3e accordingly.

### 3d. With chat history — read, reconcile, and ask for more

**Phase 1: Read chat history (this is the most recent source of truth)**

Read all files in `tmp/chat_exports/` and extract:
1. Latest project direction and goals (may differ from what's in project files)
2. Completed work (which old todos are done)
3. Abandoned or adjusted plans (what was planned but dropped, and why)
4. New plans and priorities
5. Key decisions with full reasoning (preserve the WHY, not just conclusions)
6. Referenced papers and literature
7. Valuable analysis frameworks and insights (e.g., deep analytical passages like model complexity spectrums)
8. Discovered pitfalls and issues

Save intermediate summary to `tmp/chat_summary.md`. Record the list of processed filenames to `tmp/chat_exports/.imported` (one filename per line) for incremental import tracking.

**Phase 2: Scan project and reconcile**

Scan the entire project directory (code structure, `git log`, `results/`, README, configs, code comments), then combine with `tmp/chat_summary.md` to generate all file contents.

**Critical rule — when project files and chat history conflict, chat history wins:**
- Project has todo "implement X" but chat says it was dropped → todo removed, `decisions.md` gets a REVERTED entry
- Project README says goal is A but chat changed it to B → `context.md` reflects B
- Project has old config values but chat settled on different ones → use chat values

**Phase 3: Generate/update files**

For files that already exist: append new entries, do not overwrite existing entries. For files that are empty templates: fill them in.

1. **docs/context.md** — current configuration, recent work (from `git log` + chat history), todo, open questions
2. **docs/decisions.md** — extract from chat reasoning processes; mark currently valid ones ACTIVE, dropped ones REVERTED
3. **docs/experiment_log.md** — backfill from `results/` directory and `git log` (up to 20 most recent)
4. **docs/references.md** — extract paper citations from chat and code comments
5. **docs/notes.md** — valuable insights from chat that don't fit the above categories
6. **.claude/rules/known_issues.md** — extract from code comments, chat discussions, README
7. **.claude/rules/coding.md** — infer coding conventions from existing code
8. **CLAUDE.md** — project identity file (≤80 lines, use `@path` references for details)

**Phase 4: Ask if there are more conversations to import**

After processing is complete, proactively ask:

> 这批对话已处理完毕。还有没有其他历史对话需要导入？如果有，继续放到 `tmp/chat_exports/`，我会只处理新增的文件（已导入的不会重复处理）。如果没有了，说"完成"。

If the user adds more files, repeat Phase 1-3 for the new files only (check `tmp/chat_exports/.imported` to skip already-processed files). Continue this loop until the user says done.

### 3e. Without chat history — scan project only

Scan the project directory and generate all files as in Step 3d Phase 2+3, but without chat data.

After generation, remind the user:

> 如果之后想补充对话历史，随时可以：
> 1. 安装 [AI Chat Exporter](https://saveai.net/) 浏览器扩展
> 2. 导出对话为 Markdown，放到 `tmp/chat_exports/`
> 3. 重新运行 `/init-research`，已有文件不会被覆盖，只会补充新信息

### 3f. Fill CLAUDE.md

Based on all generated files, write `CLAUDE.md`:
- ≤80 lines
- Use `@path` to reference detailed documentation (e.g., `@docs/context.md`, `@.claude/rules/coding.md`)
- Include session rules (wrap-up, subagent code execution rules, etc.)
- Include concise project overview

### 3g. Verification report

Report to the user:
- Which new files were created
- Which existing files were populated/updated
- How many decisions / experiments / references were extracted
- If session history was found in 3b, mention how many sessions were read
- Briefly explain the auto-resume mechanism:

> 下次打开 Claude Code 时，会自动读取项目状态并汇报，不需要手动操作。
> 工作结束前使用 `/wrap-up` 保存 session 信息。

### 3h. Cleanup

- **Keep** `tmp/chat_exports/` and `tmp/chat_exports/.imported` (for incremental import)
- **Delete** `tmp/chat_summary.md` (information has been extracted into formal files)

## Reference

For detailed workflow documentation, see `~/.claude/skills/research-toolkit/references/onboarding-guide.md`.
