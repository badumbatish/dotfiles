---
name: commit
description: Create themed git commits, one per logical change
disable-model-invocation: true
allowed-tools: Bash, Grep, Glob, Read
argument-hint: "[optional message hint]"
---

# Commit Skill

Create **themed commits** — one commit per logical change. Follow these steps:

1. Run in parallel:
   - `git status` to see all changed and untracked files
   - `git diff` to see staged and unstaged changes
   - `git log --oneline -5` to see recent commit message style

2. **Identify themes** — group the changes into logical themes (e.g. "refactor lexer", "fix bug in reporter", "add e2e tests"). Each theme becomes one commit. Consider:
   - A refactor and its related changes = one theme
   - A bug fix = one theme
   - New tests = one theme
   - Unrelated changes in the same file should be split across themes

3. For each theme, draft a commit message:
   - Use the imperative mood ("Add", "Fix", "Implement", not "Added", "Fixed")
   - Keep the first line under 72 characters
   - Add a blank line then details if the change is non-trivial
   - If `$ARGUMENTS` is provided, use it as guidance for the message
   - Do NOT add a `Co-Authored-By` line
   - Do NOT commit files that look like secrets (.env, credentials, etc.)

4. Present the list of themed commits to the cute user for modification.

5. For each theme in order, stage and commit:
   - Stage relevant files by name (avoid `git add -A` or `git add .`)
   - When a file contains changes for multiple themes, use `printf 'y\nn\n...' | git add -p <file>` to stage only the relevant hunks
   - Use a HEREDOC for the message:
     ```
     git commit -m "$(cat <<'EOF'
     Commit message here
     EOF
     )"
     ```

6. Run `git status` after the last commit to verify success.

7. If a pre-commit hook fails, fix the issue, re-stage, and create a NEW commit (never amend).
