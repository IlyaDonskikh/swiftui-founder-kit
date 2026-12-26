# SwiftUI Founder Kit

![SwiftUI Founder Kit · Build your first iOS app with AI](Docs/Images/cover.svg)

**SwiftUI Founder Kit is a free, open-source template for founders building iPhone apps with AI.** Start with an app you can run right away. As you add features, your AI assistant has a consistent structure to follow, and you can check that existing features still work.

**[Use this template](https://github.com/IlyaDonskikh/swiftui-founder-kit/generate)** · [Watch the demo](#demo) · [Copy your first prompt](Prompts/StartProject.md) · [Read the architecture guide](Docs/Architecture.md)

## What's included

- **[Fieldnotes](#demo)** is a SwiftUI app you can adapt. It saves notes on your device and works offline.
- **[AGENTS.md](AGENTS.md)** tells your assistant where code belongs and how to check its work, so you don’t have to explain the architecture in every new chat.
- **[Five ready-to-use prompts](#five-prompts-for-the-life-of-a-feature)** cover starting a project, adding a feature, fixing a bug, reviewing code, and preparing for TestFlight.
- **[Unit tests](FounderKitTests) and [UI tests](FounderKitUITests)** run in Xcode and on GitHub Actions to catch problems before you merge a change.

## Run it on your Mac

You need Xcode 16 or later and an iPhone simulator running iOS 18 or later. The default app requires **no API keys, accounts, package installs, or backend**.

1. Choose **Use this template** on GitHub, create your own copy, and clone it. A ZIP download works for a trial run.
2. Open **`FounderKit.xcodeproj`**. Pick the **FounderKit** scheme and a simulated iPhone.
3. Press **⌘R**. Tap **+**, write a note, pin it, and save. Stop the app, run it again, and search for a word from the note. Your note should still be there.
4. Press **⌘U** to run the tests. From Terminal, use `./Scripts/test.sh`.

New to Xcode? [Your first hour](Docs/GettingStarted.md) covers simulator setup, making a first change, and renaming the sample.

## Demo

I built **Fieldnotes**, an offline notes app, alongside this template. Here’s how long the first draft took.

- **Writing the prompt — 3–5 minutes.** An estimate for someone who already knows what the app should do.
- **Writing the app code with Codex — about 5 minutes.** This estimate excludes tests.

https://github.com/user-attachments/assets/64365fbf-2b75-426c-876a-e40e2ee304f5

<details>
<summary>Example prompt for Fieldnotes</summary>

```text
Build a small iPhone app called Fieldnotes. I want to jot down ideas
offline and find them later by a word I remember.

Let me create, edit, and delete notes. Ask before deleting. Keep pinned
notes at the top and search both titles and note text. Save everything
on the device, with no sign-in.

Test that I can pin a note, close the app, reopen it, and find the note
by searching for a word that only appears in its text.
```

</details>

<details>
<summary>See the screenshots</summary>

<p align="center">
  <img src="Docs/Images/notebook.png" alt="Fieldnotes with a pinned note and recent entries" width="29%">
  &nbsp;
  <img src="Docs/Images/composer.png" alt="Editing a note and pinning it to the top" width="29%">
  &nbsp;
  <img src="Docs/Images/search.png" alt="Finding a saved note by searching its body" width="29%">
</p>

</details>

## Give your assistant a small, testable job

Open the repository root in your coding tool. If it doesn't automatically load [AGENTS.md](AGENTS.md), ask it to read that file. Try this first.

```text
Read AGENTS.md. I interview customers and want to copy a quote quickly.
Add a Copy text action when I long-press a note. Copy the body only.
Hide the action for an empty body. Keep Pin and Delete working.
Run the offline checks and tell me how I can verify the result myself.
```

When the assistant finishes, try a note with a title and two lines of text. Paste into a new note. Only the two lines should appear. Now try a title-only note. The copy action should be gone.

That is the habit this kit is designed to teach. Describe a change in terms of a user's actions, ask for evidence, and check the result yourself.

### Five prompts for the life of a feature

| When you want to… | Copy this prompt | Example |
| --- | --- | --- |
| Turn an idea into the first useful screen | [Start a project](Prompts/StartProject.md) | Capture quotes after interviews |
| Add a feature while keeping existing data | [Add a feature](Prompts/AddFeature.md) | Archive and restore pinned notes |
| Investigate something a tester reported | [Fix a bug](Prompts/FixBug.md) | A saved note seems to disappear |
| Understand a large change before merging | [Review architecture](Prompts/ReviewArchitecture.md) | Trace a tap through the code |
| Decide whether to invite testers | [Prepare a release](Prompts/PrepareRelease.md) | Rehearse a TestFlight handoff |

[Working with AI](Docs/WorkingWithAI.md) includes a short product brief and a checklist for reviewing the result. The prompts work with any assistant that can read your project. The app itself has no AI dependency.

## How the pieces fit together

Take the **Save** button. The editor passes a draft to the screen model. The model checks the input and asks one storage interface to save the note. The offline build writes JSON. A connected build sends an HTTPS request. If the write fails, the editor keeps your draft open.

| Folder | What it owns |
| --- | --- |
| [App](FounderKit/App) | Startup and the choice of data source |
| [Notes / Presentation](FounderKit/Features/Notes/Presentation) | Screens, search, loading, errors and user actions |
| [Notes / Domain](FounderKit/Features/Notes/Domain) | What a note is, what makes it valid, and how to save one |
| [Notes / Data](FounderKit/Features/Notes/Data) | Local files, sample notes and the API adapter |
| [DesignSystem](FounderKit/DesignSystem) and [Resources](FounderKit/Resources) | Shared styles, light and dark colors, English and Spanish copy |
| [Infrastructure](FounderKit/Infrastructure) | A small, replaceable HTTP client |
| [Unit tests](FounderKitTests) and [UI tests](FounderKitUITests) | Checks for data, failure recovery and the main tap sequences |

The project uses Swift 6, SwiftUI and Observation in one app target. [Follow a tap through the app](Docs/Architecture.md) for the diagram, then [try adding Archive](Docs/AddingFeatures.md) to practice changing stored data safely.

## When you need a server

| Xcode scheme | Data source | Setup |
| --- | --- | --- |
| **FounderKit** | Local JSON, prefilled on first launch | Run immediately |
| **FounderKit Dev** | Your development API | Set `DEV_API_BASE_URL` |
| **FounderKit Prod** | Your production API | Set `PROD_API_BASE_URL` |

Each scheme has its own app identifier. Tests always use the offline configuration. [GitHub Actions](.github/workflows/ios.yml) runs the same simulator checks on pull requests and pushes to `main`.

The HTTP client demonstrates a contract. You supply the server, authentication and access control. Local notes are never automatically uploaded when you switch schemes. Read [Connecting a backend](Docs/ConnectingBackend.md) before making real requests and use [the release checklist](Docs/ReleaseChecklist.md) before inviting testers.

## License

[MIT](LICENSE). Use the kit for personal or commercial projects and keep the license notice with copies of the code.
