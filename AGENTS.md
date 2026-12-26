# Repository Guidelines

## Project Structure

BarNest is a sandboxed Swift 6 menu bar app for macOS 14 and later. `BarNest.xcodeproj` contains one application target. Source files live in `BarNest/`.

- `main.swift` starts the AppKit event loop and registers the delegate.
- `AppDelegate.swift` manages the status item, keyboard shortcuts, and reusable settings window.
- `SettingsView.swift` contains the SwiftUI settings page. Add new controls here.
- `Assets.xcassets/StatusIcon.imageset/` holds the monochrome menu bar SVG. Edit the Finder icon in `AppIcon.icon` with Icon Composer.

## Build and Run

Use Xcode 26 or later. No third-party dependencies are required. Open `BarNest.xcodeproj`, select **My Mac**, and press ⌘R to build and launch.

For a command-line Debug build, run the following from the repository root. The second command launches the resulting app.

```sh
xcodebuild -project BarNest.xcodeproj -scheme BarNest \
  -configuration Debug -destination 'platform=macOS' \
  -derivedDataPath DerivedData build
open DerivedData/Build/Products/Debug/BarNest.app
```

Use `-configuration Release` to check the optimized build. Keep generated files in the ignored `DerivedData/` or `build/` directories.

## Swift Style and Naming

Use four spaces per indentation level. Match filenames to their primary type, such as `SettingsView.swift`. Use UpperCamelCase for types and lowerCamelCase for methods and properties. Keep AppKit UI work on `@MainActor` and mark implementation details `private`. Follow existing formatting. The repository has no configured formatter or linter.

## Testing Guidelines

There is no automated test target or coverage threshold. Check native behavior on an unlocked Mac.

1. Launch BarNest. Confirm the nest and three dots appear in the menu bar without a Dock icon.
2. With another app active, click the nest. Verify that the settings window comes to the front and receives keyboard focus.
3. Test each case separately. Cover the window with another app, minimize it, or close it with ⌘W. Click the nest after each action and confirm a single settings window returns to the front.
4. Right-click the nest and choose **退出 BarNest**. Relaunch, open settings, and verify that ⌘Q also quits the app.

## Commits and Pull Requests

The initial `init` commit establishes no formal message convention. Prefer short, imperative subjects such as `Restore settings window focus`. In pull requests, explain the behavior change, link relevant issues, and list the checks performed. Include screenshots for visible changes.
