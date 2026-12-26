# Add Archive as your first feature

Archive is a good exercise because it changes the interface, stored data, and tests. It is intentionally left for you to build. The starter includes pinning, search, and deletion.

## Decide what success looks like

| When I… | I expect… |
| --- | --- |
| Archive a pinned note | It leaves the main list and its search results. |
| Open Archive | I can still read the note, including every line break. |
| Relaunch, then restore it | It returns to Pinned with the same text. |
| Archive my last active note | I can still reach Archive from the empty notebook. |
| Open a notebook made by an earlier version | All my old notes are still visible. |
| Lose connectivity during a remote save | The note stays where it was and I can retry. |

## Give the agent a reference

Start a branch and copy [AddFeature.md](../Prompts/AddFeature.md). Ask the agent to trace `togglePin` in [NotesModel](../FounderKit/Features/Notes/Presentation/NotesModel.swift) before making changes. That action already saves an update through the current repository.

A reasonable first version adds an archive flag to the note, preserves it in drafts, and provides an Archive screen with a Restore action. It keeps search scoped to the current list. Ask why if the proposed change also rewrites networking or introduces a second copy of the entire notebook.

## Check the upgrade story

A required new field can break decoding of every old entry. A default value on a Swift property alone does not make a missing key safe with synthesized decoding. Have the agent test a small pre-change JSON file. If it uses `isArchived`, one option is to decode with `decodeIfPresent(Bool.self, forKey: .isArchived) ?? false`. Check the server can store and return the new field before enabling it in connected builds.

Create a note before changing the code. Leave it installed, run the updated app with the same bundle ID, and repeat the table above. Run `./Scripts/test.sh` as well. The automated UI tests use disposable data, so they cannot verify an upgrade of your existing installation for you.
