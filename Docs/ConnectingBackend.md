# Connect your first backend

The default **FounderKit** scheme stores notes on the device. You can design and test the entire flow offline. The Dev and Prod schemes use an HTTP adapter for a server you supply. Switching schemes does not upload local notes.

## Try it in development

1. Start with a disposable development account or an isolated database. The example sends real writes and deletes.
2. Copy [Local.xcconfig.example](../Configurations/Local.xcconfig.example) to `Local.xcconfig` in the same directory. If the local file exists, edit it in place.
3. Uncomment the development address and replace the example host with your own. Leave out the `/notes` suffix.

```xcconfig
DEV_API_BASE_URL = https:/$()/dev.example.com/v1
```

The empty `$()` prevents Xcode from treating the two slashes as a comment. The app receives `https://dev.example.com/v1`.

4. Select **FounderKit Dev** in Xcode and run. An empty account should show the empty state when your server returns `[]`.
5. Create a note, edit it, pin it and reopen the app. Delete it and reopen once more. Confirm the changes persisted on your server.

## Agree on the contract

The sample [API adapter](../FounderKit/Features/Notes/Data/APINotesRepository.swift) appends each path to the base URL above.

| Action | Request | Successful response |
| --- | --- | --- |
| Load all notes | `GET /notes` | `200` and a JSON array of notes, each with a unique ID |
| Create or replace a note | `PUT /notes/{id}` and the complete JSON note | `200` or `201` and the persisted note with the same ID |
| Delete a note | `DELETE /notes/{id}` | `204` with no body |

The app creates a UUID before the first save. Repeating a PUT with that ID must update the same record. Return timestamps in UTC with whole seconds. A single note looks like this.

```json
{
  "id": "7D57EA1D-1292-42B2-B1A5-7BC2480CF443",
  "title": "Trip",
  "body": "Bring a camera",
  "isPinned": false,
  "updatedAt": "2025-01-01T00:00:00Z"
}
```

If your API returns a different shape, adapt it in the Data folder. Keep the [repository contract](../FounderKit/Features/Notes/Domain/NotesRepository.swift) stable so the screens continue to work offline. Update the sample responses in [NotesRepositoryTests](../FounderKitTests/NotesRepositoryTests.swift) to exercise your changes without contacting a server.

## Before real users

The sample assumes a single writer and has no login, access controls or conflict handling. Add your own authentication and enforce access per user on the server before storing personal data. Keep privileged credentials on your server. Build settings can be read from the shipped app.

Set `PROD_API_BASE_URL` separately when you are ready to use **FounderKit Prod**. Verify the host and account before making a write.
