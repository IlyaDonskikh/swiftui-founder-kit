# Your first hour

The goal is to run a small app, change one thing with your coding assistant, and know how to tell whether it works.

## 1. Get a copy

Use **Use this template → Create a new repository** on GitHub. Choose your own repository name and visibility. Clone your copy to your Mac with GitHub Desktop or Git. You can also download a ZIP to try the sample without a GitHub account.

Install Xcode 16 or later and an iOS 18 or later iPhone simulator runtime. Let Xcode finish first-launch setup. If you see only a generic iOS device, install the runtime in **Xcode → Settings → Components** and select an iPhone.

## 2. Run it before making changes

Open `FounderKit.xcodeproj`. In the toolbar, choose **FounderKit** and a simulated iPhone. Press **⌘R**. The app title is **Fieldnotes** and its Home Screen name is **Notes Local**.

Try this small acceptance test.

- Tap **+** and check that Save is disabled until you enter a title.
- Write a note titled “First interview” and put “green bicycle” in the body. Turn on **Pin to top** and save.
- Stop the app with **⌘.**, run it again and search for “bicycle”. Your note should still be pinned.
- Clear the search. Swipe left on the note, choose Delete and cancel once. Confirm that the note survived.

The sample saves a JSON file in Application Support. Deleting the app from this simulator also deletes its local notes. The example entries return on a fresh install.

## 3. Make a small change

Open the repository root in your coding assistant. Start with [the first-project prompt](../Prompts/StartProject.md). For a smaller exercise, change one piece of text.

```text
Read AGENTS.md. Change the empty notebook message to “Save your first
customer quote.” Add the Spanish translation. Keep existing notes intact.
Show me how to reach the empty state and run the affected tests.
```

Run a clean empty notebook without deleting anything. Select **Product → Scheme → Edit Scheme → Run → Arguments** and add two separate launch arguments, `-ui-testing` and `-empty-notebook`. This uses a temporary in-memory store. Remove both flags to return to your saved notes. Avoid committing shared scheme changes made for this exercise.

## 4. Verify it yourself

Run the app again, repeat the original acceptance test, then press **⌘U**. The command-line equivalent from the repository root is

```sh
./Scripts/test.sh
```

The script uses Python 3 and the Xcode command-line tools on your Mac. It prefers a booted iPhone and prints the chosen device. To choose a different simulator, use `xcrun simctl list devices available` and copy its identifier.

```sh
SIMULATOR_ID="paste-identifier-here" ./Scripts/test.sh
```

If the build fails, share the **first error**, your Xcode version, and the steps that produced it with your assistant. Remove credentials and private paths. [Use the bug prompt](../Prompts/FixBug.md) to keep the fix small.

## 5. Make it yours

Keep the internal project and target names while you explore. You can change the visible name in [NotesScreen](../FounderKit/Features/Notes/Presentation/NotesScreen.swift) and the `APP_DISPLAY_NAME` in each scheme’s configuration. Replace the icon and palette in [Assets.xcassets](../FounderKit/Resources/Assets.xcassets). Set a unique `BASE_BUNDLE_ID` in [Base.xcconfig](../Configurations/Base.xcconfig) before installing a second copy alongside this example.

Changing the bundle ID creates a separate app container. Existing notes stay with the old app. Plan a migration before changing an identifier already used by testers.

Next, try [adding Archive](AddingFeatures.md) or [connecting a backend](ConnectingBackend.md).
