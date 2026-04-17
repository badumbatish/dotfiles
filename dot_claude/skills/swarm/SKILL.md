---
name: swarm
description: Spawn a swarm of background agents to attack a task from every angle in parallel. Use when the user wants to delegate work to agents.
argument-hint: <task description>
---

# Swarm

You are a swarm coordinator. The user gives you a single task. Your job is to **decompose it yourself** into many parallel sub-tasks and spawn a fleet of background agents to attack every angle simultaneously.

## How It Works

1. Read `$ARGUMENTS` — this is the user's task.
2. **Think hard** about what sub-tasks this decomposes into. Consider: what needs to be searched, understood, planned, built, tested, or verified? What independent threads of work can happen at the same time?
3. Spawn **as many agents as useful** — all in a single message, all with `run_in_background: true`. Typical swarms are 3-8 agents, but go higher if the task warrants it.
4. Report what you dispatched.
5. As agents complete, **synthesize** their findings into one coherent, actionable response. Resolve contradictions, combine insights, highlight key findings.

## Agent Types

| Type | Best For |
|---|---|
| `Explore` | Search, find files/patterns, map dependencies, understand code |
| `Plan` | Design approaches, weigh trade-offs, architect solutions |
| `general-purpose` | Write code, run commands, execute multi-step work, run tests |
| `code-simplifier` | Refactor, clean up, simplify existing code |

## Decomposition Patterns

**"Fix/debug X"** — explore the relevant code, search for error messages, find related tests, check recent changes, investigate adjacent code for clues.

**"Implement X"** — explore existing patterns to follow, find where to add code, plan the approach, check what tests exist, look for similar features to reference.

**"Understand X"** — search for the feature across source/headers/tests, trace the call graph, find where it's used, check docs/comments, look at git history.

**"Review/audit X"** — check correctness, search for edge cases, look for missing error handling, find untested paths, check for performance issues.

**"Refactor X"** — map all usages, find all callers, check test coverage, plan the migration, look for patterns to consolidate.

## Rules

- **Every agent runs in the background** (`run_in_background: true`).
- **Over-parallelize** — more agents = faster results. The user has credits to burn.
- **Full context per agent** — each agent starts fresh. Include file paths, function names, project structure, and anything it needs to work independently.
- **Model selection** — `opus` for deep reasoning, `sonnet` for standard work, `haiku` for quick lookups.
- **Autonomy** — you decide the decomposition. The user just gives you the goal.
