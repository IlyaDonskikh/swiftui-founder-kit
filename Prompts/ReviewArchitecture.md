# Review the architecture

Use this before merging a large change or deciding whether to refactor. The review is read-only. Replace the first paragraph to narrow its scope.

```text
Review this branch against its base, including uncommitted changes.
If the base is unclear, state which files you can evaluate confidently.

Read AGENTS.md and Docs/Architecture.md. Leave all project files unchanged.
Follow one important user action from the view through the model and the
repository, then back to what the user sees.

Check for data loss on upgrade, duplicated requests, stale results after
navigation, failed saves, divergent offline and API behavior, and missing
tests. Identify any place where a small product change now requires
editing several unrelated features.

Give me at most five findings, ordered by user impact. For each, cite the
file and line, explain how to trigger the problem, and suggest the smallest
fix and a test that would catch it. Distinguish confirmed problems from
risks. If there is no material issue, say so.

Finish with what you would fix before shipping and what can safely wait.
Avoid proposing a new framework or abstraction without a concrete need.
```

For a follow-up, ask the agent to address a specific finding and rerun the relevant checks. Review that change before moving to the next one.
