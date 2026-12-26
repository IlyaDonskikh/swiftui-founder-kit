# Add one feature

This prompt works as written with Fieldnotes. For a different feature, replace the first two paragraphs with your goal and a few outcomes you can verify on screen.

```text
I want to archive notes so I can clear my list without losing anything.

A note I archive disappears from the main list and its search results.
I can find it in Archive and restore it. Its text and pin status survive.
Closing and reopening the app preserves the change. Notes saved before
this feature remain visible in the main list.

Read AGENTS.md. Trace the existing pin action from the screen to storage.
Explain which parts you can reuse, then implement the smallest complete
change. Include a way out of an empty Archive and keep the note accessible
if a save fails.

If you add an archive flag, decode a missing field as false. Test a real
older JSON shape with the field absent. Check what the API must support
and document any required backend change. Do not assume a live server
supports the new field.

Add focused tests for archive, restore, search and persistence. Run the
offline checks. Give me the steps to verify the feature on a simulator,
including what to expect when archiving the last visible note.
```

Try the example with a pinned note. Restoring it should bring it back to the pinned group.
