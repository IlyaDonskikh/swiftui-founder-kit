# Working in SwiftUI Founder Kit

This is a Swift 6 app for iOS 18+ using SwiftUI and Observation. The bundled Fieldnotes example runs offline in Xcode 16+ with the `FounderKit` scheme. Keep that path working without keys, accounts, or external packages.

## Start with the user action

- Restate the requested outcome in one sentence. Trace the closest existing flow and its tests before editing.
- For a straightforward change, proceed. Ask when a choice affects the product, user data, privacy, or cost. Explain tradeoffs in plain English.
- Keep the diff focused. Preserve unrelated work. If asked for a review or an explanation, leave the code unchanged.

## Follow the Notes example

Use `FounderKit/Features/Notes` as a working reference. Keep a feature's files together. Add a layer only when it has a job.

| When changing | Start here |
| --- | --- |
| A screen or interaction | `Presentation` for SwiftUI views and the `@MainActor @Observable` model that owns screen state |
| Business rules or a storage contract | `Domain` for plain Swift types and repository protocols |
| Local persistence or HTTP mapping | `Data` for repository implementations |
| Which implementation the app uses | `FounderKit/App` for startup and dependency wiring |
| Shared visual or technical behavior | `FounderKit/DesignSystem` and `FounderKit/Infrastructure` |

- Views send actions to the model. Keep networking and file access behind the repository. Handle cancellation without displaying a failure.
- Reuse existing components, respect Dynamic Type, and give icon-only controls accessible names. Add English and Spanish UI copy to `Localizable.xcstrings`.
- Preserve saved JSON when fields change. Test decoding an older record. Never clear a user's data to fix a decoding error.
- Check both local and API behavior when changing a contract. Document server requirements in [Connecting a backend](Docs/ConnectingBackend.md). Avoid guessing endpoints or sending private data to external services.
- Keep local overrides in the ignored `Configurations/Local.xcconfig`. Any value shipped inside an app is readable. Keep server secrets on the server.

## Verify and hand back

1. Cover behavior in `FounderKitTests` with Swift Testing. Use `FounderKitUITests` and XCUITest for important user journeys. For a bug, add a regression case that would fail before the fix.
2. Run `./Scripts/test.sh` on a Mac with Xcode and an iPhone simulator. Use offline data. For visible changes, inspect the affected screen, including meaningful empty and failure states.
3. Explain what changed, how to try it, what passed, and what remains unverified. Include any decisions the founder should review.

Wait for explicit instructions before pushing code, publishing builds, or making changes to live services.
