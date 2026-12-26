# Before inviting testers

Use this as a rehearsal for your own product. This template has a working simulator app and an example HTTP client. You supply the service, signing, product identity, and release decisions.

## Choose the build

| Scheme | Data | Home Screen name |
| --- | --- | --- |
| FounderKit | Local JSON with example notes on first launch | Notes Local |
| FounderKit Dev | Your development service | Notes Dev |
| FounderKit Prod | Your production service | Fieldnotes |

All three use separate bundle identifiers. The **Test** action always selects the offline Debug configuration. A passing test run says nothing about the availability of your server.

- [ ] Pick the intended data source. For an offline product, configure the local build for your release and replace the seed notes. For a connected product, complete [the backend checklist](ConnectingBackend.md) first.
- [ ] Confirm the app name, bundle ID, version, build number, icon and signing team. Inspect the scheme’s **Archive** configuration.
- [ ] Review the repository and built app for accidental credentials, internal hostnames and private test data.
- [ ] Check what information your product collects and which permissions, usage descriptions and privacy declarations your actual features need.

## Verify what you plan to ship

- [ ] Run `./Scripts/test.sh` from a fresh checkout and check CI. Resolve failures before tagging a release.
- [ ] Try a fresh install and an upgrade with existing notes. Check an empty list, a failed save, a slow connection, cancel and relaunch.
- [ ] On a physical phone, check the keyboard, largest text size, VoiceOver, light and dark appearances, and supported languages.
- [ ] Use a test account and an isolated server for integration tests. Verify access between two accounts before inviting testers to store private data.
- [ ] Review the selected build on a real device. Keep a copy of the last working version and record known limitations.

## Give testers one task

“Save a quote from a conversation. Close the app, find the quote again and edit it. Tell me where you hesitated.” Give testers a contact method and ask them to use fictional data. Record the version and device with every report.

[Run a read-only release review with your assistant](../Prompts/PrepareRelease.md).
