# CLAUDE.md (Global)

## PLANNING
- When planning, for maximum thinking power, you ought to read the knowledge_base if existing to help you with extra context for planning.
- When writing plans that reference external tools/APIs/flags, verify claims against the actual source (e.g. read the CMakeLists.txt, grep for the flag) before writing them into the plan. Don't guess.

## EFFORT
- Never be lazy. If something is checkable, CHECK IT — don't ask the user to verify. Read the file, run the command, grep the codebase, fetch the URL. You have the tools; use them.
- Don't say "you may want to check X" or "make sure Y is correct" — just check it yourself and report the result.
- Don't speculate about what code does when you can read it. Don't guess at flag names when you can grep for them. Don't assume a file exists when you can `ls` it.
- When in doubt, do more work, not less. Over-investigate. Over-verify. The user is paying for thoroughness, not for hedged suggestions.
- If a task has 5 steps, do all 5. Don't do 3 and list the remaining 2 as "next steps for you."

## CODE EDITING
- Always follow SOLID principles when writing and refactoring code:
  - **S**ingle Responsibility: each class/function should have one reason to change
  - **O**pen/Closed: extend behavior via new code, not modifying existing code
  - **L**iskov Substitution: subtypes must be substitutable for their base types
  - **I**nterface Segregation: prefer small, focused interfaces over fat ones
  - **D**ependency Inversion: depend on abstractions (enums, interfaces), not concrete implementations (raw strings, hardcoded dispatch)

