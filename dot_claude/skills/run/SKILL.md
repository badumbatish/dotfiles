---
name: run
description: Run a shell command and summarize the result. Use for commands with potentially verbose output like test suites, builds, linters.
context: fork
allowed-tools: Bash
model: haiku
---

Run the following command:
$ARGUMENTS

Then provide a concise summary of the output:
- Success or failure
- Key errors/warnings with file paths and line numbers
- Count of passed/failed if it's a test suite
- Keep it under 10 lines
