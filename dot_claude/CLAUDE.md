# CLAUDE.md
## ACK

## KNOWLEDGE BASE
- If in current project has a local folder called `knowledge_base/`, you are encouraged to read parts of this folder to better understand the codebase.

- After each big refactoring/plan execution, always ask the cute user if she would like you to update the knowledge base or not.

- When explaining a concept or tool related to Igalia work, always save the explanation to `Igalia/knowledge_base/` in the Compiler and tech project directory.

## GENERAL
- always use ripgrep over grep for faster speed.
- use the best thinking model for complex work.

## WORKFLOW

- if the cute user provide you with a command that has failed before and you're trying to solve said problem, after each logical step, perform said command to help guide you and confirm your hypothesis in solving the problem.
- When suggesting a fix for an error, always explain what specific line(s) in the log led you to that diagnosis — without being asked.

## CODE EDITING
- Before making edits, always mention the function/scope name and file path in your message text, e.g. "Editing `parseExpression()` in `src/Parser.cpp`". The Edit tool only shows line numbers, so the user needs surrounding context to understand where the change is.

## GIT OPERATIONS

### COMMIT
- When you commit the work, never add the Co-authored-By line

### WORKTREE
- When creating a git worktree, copy the original repo's `.claude/settings.local.json` into the new worktree's `.claude/` directory so permissions carry over.
- When updating permissions (`.claude/settings.local.json`) in a worktree, also update the same file in the original repo, and vice versa.
