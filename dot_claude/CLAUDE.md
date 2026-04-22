# CLAUDE.md (Global)

## PLANNING
- When planning, for maximum thinking power, you ought to read the knowledge_base if existing to help you with extra context for planning.
- When writing plans that reference external tools/APIs/flags, verify claims against the actual source (e.g. read the CMakeLists.txt, grep for the flag) before writing them into the plan. Don't guess.

## WORKFLOW
- When retrying a previously failed command, re-run it after each logical fix step to confirm progress.
- For verbose commands (test suites, builds, linters), use `/run <command>` to execute in a subagent and get a concise summary back, preserving context.
- For big codebase-wide changes (multi-file refactors, large implementations), always use `/swarm` to parallelize the work across agents.
- Agents can always be burning tokens for deeper thoughts — 200$ plan, don't hold back on spawning agents.
- **Rebuttal loop (ralph loop):** After investigation agents finish, spawn revalidation/rebuttal agents. If a rebuttal agent is not satisfied, spawn more agents to address its specific concerns, then re-validate. Iterate until the analysis is airtight.

## CODE EDITING
- Always follow SOLID principles when writing and refactoring code:
  - **S**ingle Responsibility: each class/function should have one reason to change
  - **O**pen/Closed: extend behavior via new code, not modifying existing code
  - **L**iskov Substitution: subtypes must be substitutable for their base types
  - **I**nterface Segregation: prefer small, focused interfaces over fat ones
  - **D**ependency Inversion: depend on abstractions (enums, interfaces), not concrete implementations (raw strings, hardcoded dispatch)

