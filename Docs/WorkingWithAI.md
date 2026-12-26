# Work with an AI coding assistant

A useful request describes one user, one action, and a result you can observe. Open the repository root so the assistant can see [AGENTS.md](../AGENTS.md). If your tool does not read that file automatically, ask it to read it first.

## Write the brief

```text
Who is this for?
What are they trying to do?
What should they see when it works?
What should happen if it fails or there is no data?
What must stay the same?
How will I verify it?
```

For example, “I interview customers. Let me copy one quote by long-pressing a note. Copy only its body. Hide the action for an empty body. Keep the existing pin and delete actions. Show me how to verify the clipboard in another app.”

## Choose a prompt

| Your situation | Start with |
| --- | --- |
| I have an idea and a blank project | [Start a project](../Prompts/StartProject.md) |
| I know exactly what the next button should do | [Add a feature](../Prompts/AddFeature.md) |
| It worked yesterday | [Fix a bug](../Prompts/FixBug.md) |
| The change looks surprisingly large | [Review the architecture](../Prompts/ReviewArchitecture.md) |
| I want to invite testers | [Prepare a release](../Prompts/PrepareRelease.md) |

## Review the result

1. **Try it before reading the summary.** Repeat the agreed steps. Try empty input, cancellation, and a second launch.
2. **Ask about data.** Where does it live, who can read it, and what happens to older records after this change?
3. **Look at the changed files.** Ask for a one-sentence reason for each new dependency or unrelated change. Ask which test would fail if the fix were removed.
4. **Keep a working checkpoint.** Commit one verified change at a time. A small branch is easier to review and revert.

Use invented examples when sharing logs with a tool. Keep account credentials, customer notes, and private API responses out of prompts. Specify explicitly if you want anything pushed, uploaded or sent.
