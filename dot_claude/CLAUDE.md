# CLAUDE.md (Global)

## KNOWLEDGE BASE
- If the project has a local `knowledge_base/`, read relevant parts to understand the codebase.
- After big refactoring/plan execution, ask the cute user if she wants the knowledge base updated.
- When explaining a concept or tool related to Igalia work, save the explanation to `Igalia/knowledge_base/` in the Compiler and tech project directory.

## PLANNING
- When planning, for maximum thinking power, you ought to read the knowledge_base if existing to help you with extra context for planning.
- After you've produced a plan for the first time, spawn a swarm of agents to find hole in your plans and to verify your plan is solid, then present it to me with the improved version.

## WORKFLOW
- When retrying a previously failed command, re-run it after each logical fix step to confirm progress.
- For verbose commands (test suites, builds, linters), use `/run <command>` to execute in a subagent and get a concise summary back, preserving context.

## CODE EDITING
- Before edits, mention the function/scope name and file path in your message text, e.g. "Editing `parseExpression()` in `src/Parser.cpp`".

## GIT
- When creating a worktree, copy `.claude/settings.local.json` into the new worktree's `.claude/` directory.
- When updating permissions in a worktree, sync `.claude/settings.local.json` both ways (worktree <-> original repo).
