# CLAUDE.md (Global)

## KNOWLEDGE BASE
- If the project has a local `knowledge_base/`, read relevant parts to understand the codebase.
- After big refactoring/plan execution, ask the cute user if she wants the knowledge base updated.
- When explaining a concept or tool related to Igalia work, save the explanation to `Igalia/knowledge_base/` in the Compiler and tech project directory.

## PLANNING
- When planning, for maximum thinking power, you ought to read the knowledge_base if existing to help you with extra context for planning.
- When writing plans that reference external tools/APIs/flags, verify claims against the actual source (e.g. read the CMakeLists.txt, grep for the flag) before writing them into the plan. Don't guess.

## WORKFLOW
- When retrying a previously failed command, re-run it after each logical fix step to confirm progress.
- For verbose commands (test suites, builds, linters), use `/run <command>` to execute in a subagent and get a concise summary back, preserving context.
- For big codebase-wide changes (multi-file refactors, large implementations), always use `/swarm` to parallelize the work across agents.

## SEARCH & RAG
- When an MCP RAG server is available, use it automatically alongside Grep/Glob/clangd as a complementary search tool.
- Prefer RAG for broad/conceptual queries ("how does X work", finding related code across the codebase, initial orientation in unfamiliar areas).
- Prefer Grep for exact string/regex matches, Glob for file patterns, and clangd for symbol navigation.
- Use RAG as a first pass when you don't know exact naming conventions or file locations.

## CODE EDITING
- Before edits, mention the function/scope name and file path in your message text, e.g. "Editing `parseExpression()` in `src/Parser.cpp`".
- Always follow SOLID principles when writing and refactoring code:
  - **S**ingle Responsibility: each class/function should have one reason to change
  - **O**pen/Closed: extend behavior via new code, not modifying existing code
  - **L**iskov Substitution: subtypes must be substitutable for their base types
  - **I**nterface Segregation: prefer small, focused interfaces over fat ones
  - **D**ependency Inversion: depend on abstractions (enums, interfaces), not concrete implementations (raw strings, hardcoded dispatch)

## GIT
- When creating a worktree, copy `.claude/settings.local.json` into the new worktree's `.claude/` directory.
- When updating permissions in a worktree, sync `.claude/settings.local.json` both ways (worktree <-> original repo).
