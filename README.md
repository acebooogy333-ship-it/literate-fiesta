# literate-fiesta

A SwiftUI browser powered by WebKit's `WebPage` and `WebView`, with address entry, navigation history, private windows, page search, sharing, and webpage export.

## Run on iOS 27.1

Prerequisites: macOS and an Xcode installation that provides the iOS 27.1 SDK.

From this directory, run:

```sh
./run.sh
```

That single command downloads the iOS 27.1 Simulator runtime if needed, creates or reuses a dedicated iPhone simulator, builds the app without Simulator code signing, installs it, and launches it. The initial runtime download is large and can take several minutes.

Build products are stored in `.build/DerivedData`.

## Open in Xcode

```sh
open LiterateFiesta.xcodeproj
```

Select the shared **LiterateFiesta** scheme and an iOS 27.1 simulator. The app's deployment target is iOS 26.4. To run on a physical device, choose your development team under **Signing & Capabilities**.
