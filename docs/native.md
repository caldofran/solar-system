# Whymu for iPad and iPhone

The SwiftUI app runs on iOS and iPadOS 18 or later. It renders a native RealityKit scene, calculates positions locally and bundles the educational content. Once installed, it can run with your computer turned off. Network access is useful for recent ISS elements and optional iCloud sync.

## Build the native app

Use a Mac with Xcode, an iOS simulator runtime, [XcodeGen](https://github.com/yonaskolb/XcodeGen) and the [web project's Node tools](../README.md#getting-started). From the repository root, run the following commands.

```sh
npm ci
npm run native:prepare
open Apps/iOS/Whymu.xcodeproj
```

In Xcode, select the **Whymu** scheme, pick an iPad or iPhone simulator and press **Run**. The project embeds the **StationWidget** extension. XcodeGen recreates the project from [project.yml](../Apps/iOS/project.yml), so edit the specification for lasting changes. Run the prepare command again after adding or moving files.

### Install on a physical device

The default configuration supports a free **Personal Team** and stores explorer progress on the device. In Xcode, turn on **Automatically manage signing** and select the same team in **Signing & Capabilities** for **Whymu** and **StationWidget**. Select your connected device and press **Run**. Apple expires Personal Team development profiles after seven days. Run the app from Xcode again to renew the installation. [Apple's developer account overview](https://developer.apple.com/help/account/basics/about-your-developer-account)

To keep your signing settings after regenerating the project, create `Apps/iOS/Local.xcconfig`. This file is ignored by Git. Set `DEVELOPMENT_TEAM` to your Xcode team ID. If Xcode reports that the bundle identifier is unavailable, also set `ORBITA_BUNDLE_ID` to a unique identifier such as `com.example.Orbita`. The widget and test identifiers derive from it. Changing the ID installs a separate app with its own local profiles.

If the app installs and the device calls your developer profile untrusted, open **Settings → General → VPN & Device Management** and follow the prompt for your own Apple Development profile. The device also needs [Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).

### Enable iCloud sync

Use an Apple Developer Program team and enable iCloud key-value storage for the app's identifier. Set `ORBITA_ICLOUD_SYNC = YES` in `Apps/iOS/Local.xcconfig`. This sets the app's signing entitlement and enables the sync control in the profile screen. Keep the same app identifier and team on both devices. [Apple's iOS capabilities](https://developer.apple.com/help/account/reference/supported-capabilities-ios)

## First flight

Select **AnatomyLab2** to run [AnatomyLab 2.0](product/anatomy/lab2.md), the independent head-to-foot viewer. Select a team for that target alone for physical installation. It shares the atlas, model and controls with Whymu. It has its own language preference and runs independently of the museum and widget.

For the isolated [right-arm study](product/anatomy/realitykit.md), select the **AnatomyLab** scheme after generating the project. It shares the arm model and controls with Whymu and has its own app identity and tests. Run the same simulator checks below with `-scheme AnatomyLab` when changing the study.

Select **Whymu** for the [two-room review](product/review/README.md). Keep the existing bundle identifiers and signing team when updating an installation. The app uses the original [profile keys and storage](product/upgrade.md). The `orbita://iss` widget route goes directly to Órbita.

On a fresh launch, the sheet with the Whymu W folds into Pliegue. The bird flies to its button as the entrance appears. Tap anywhere or press Escape to skip the flight. Hiding the guide or enabling Reduce Motion skips it automatically. Returning from a room or resuming the app keeps your place.

- From the entrance, tap a model or its label. **Museum** returns from either room. Turn the guide on to open Pliegue's folding demonstration. The language and explorer controls are available across rooms.
- In [Anatomy](product/anatomy/visit.md), turn the body and switch between skeleton, muscles, organs and blood vessels. Locate the heart, then choose **Right arm**. Bend the elbow, listen to an explanation or try the optional challenge. Return to the atlas to continue your comparison.
- In **Passport**, revisit a planet, a medal or the elbow and try the [Earth and Moon comparison](product/experiment.md). Each explorer has separate discoveries and explanation preferences.

### Pliegue artwork

The app icon and [launch screen](../Apps/iOS/App/LaunchScreen.storyboard) share the [flat paper artwork](../Apps/iOS/App/Assets.xcassets/PlieguePaper.imageset/PlieguePaper.svg). Its facets match the open sheet in [PliegueModel](../Apps/iOS/App/Museum/PliegueStudio.swift). If the artwork changes, regenerate the opaque icon from the repository root with `rsvg-convert` from librsvg.

```sh
rsvg-convert -w 1024 -o Apps/iOS/App/Assets.xcassets/AppIcon.appiconset/Icon.png \
  Apps/iOS/App/Assets.xcassets/PlieguePaper.imageset/PlieguePaper.svg
```

Keep the paper centered in the full window during launch. The storyboard and [first animation frame](../Apps/iOS/App/Museum/PliegueEntrance.swift) use 120 points in compact width and 180 in regular width.

### Inside Órbita

- Tap the astronaut to create separate explorers. Each explorer keeps their own discoveries, level, stars, medals, quiz attempts and replay progress in SwiftData. Use a nickname. Optional iCloud sync shares profile data across devices using the same Apple Account.
- Tap **Objects** or a name in the scene. The speaker reads the fact card in the selected language. Tap the card title to collapse it. In Settings you can adjust orbit lines, names, proportional distances, sound and haptics.
- Tap the date to travel through time, use the arrows to change direction or speed and tap **Now** to resume live time. In **Events**, the bell schedules a local reminder an hour before an upcoming eclipse maximum. It does not predict visibility from your city.
- Try **Missions → Experiments**. [Day and night, Moon phases and Saturn’s rings](product/review/orbita/README.md) are local demonstrations. Drag the model, use a named position or press the left and right arrow keys. **Check** evaluates a separate challenge. **Save finding** keeps a private comparison under **Passport → My findings**.
- Open **Missions** for the [shared adventures](../README.md#play-together). The six additional exploration quests cover finding Saturn, ordering planets by size, identifying a surface, visiting eclipses, tracking the ISS and visiting Jupiter's moons. Return to the quest after exploring to collect the reward.
- Open **ISS** to track the station, rotate its 3D model or explore its history. The [same validity rules as the web tracker](../README.md#track-the-international-space-station) distinguish estimates from demonstrations. Add the ISS widget from the system widget gallery. It displays the estimate for the time printed on the widget. Tap it to open the live tracker. WidgetKit schedules refreshes, and the widget keeps a separate local cache.
- **Sky** starts with a manually adjustable view. Choose a city or enter coordinates, or allow location and motion access to orient the map. This mode uses the real sky at the current time. The Sun is excluded. Follow [NASA’s viewing safety guidance](https://science.nasa.gov/eclipses/safety/).
- **AR** opens a 3D preview. On supported hardware, choose **Use camera**, scan a clear horizontal surface and place the model. Tap a planet, pinch to resize or twist with two fingers. The preview remains available when the camera is unavailable.

## Extend the app

| Area | Start here |
| --- | --- |
| App state, navigation, clock and details | [WhymuApp.swift](../Apps/iOS/App/WhymuApp.swift), [Clock.swift](../Apps/iOS/App/Clock.swift), [Details.swift](../Apps/iOS/App/Details.swift) |
| Entrance, routing, Pliegue and passport | [Museum](../Apps/iOS/App/Museum) and [Passport](../Apps/iOS/App/Passport) |
| Anatomy and shared lessons | [Room](../Apps/iOS/App/Anatomy), [body atlas](../Apps/iOS/AnatomyLab2), [arm renderer](../Apps/iOS/AnatomyLab), [anatomy content](../src/anatomy.ts) and [experiment](../src/experiment.ts) |
| Positions, rotation, orbits and sky coordinates | [AstronomyKit](../Packages/AstronomyKit/README.md) and [Scene](../Apps/iOS/App/Scene) |
| ISS propagation, providers, model and ground track | [SpaceStationKit](../Packages/SpaceStationKit/README.md), [Station](../Apps/iOS/App/Station) and [Widget](../Apps/iOS/Widget) |
| Guided Órbita lessons | [Bilingual scripts](../src/lessons.ts), [interactive models and controls](../Apps/iOS/App/Lessons) and [profile storage](product/upgrade.md) |
| Profiles and quests | [Games](../Apps/iOS/App/Games) |
| AR, location and motion | [Observing](../Apps/iOS/App/Observing) |
| Eclipse reminders | [EventBrowser.swift](../Apps/iOS/App/EventBrowser.swift) |

Use the [web content guide](technical-guide.md#missions) to author both languages. The [exporter](../scripts/export-catalog.mjs) reads the web catalog and generates the JSON decoded by [Catalog.swift](../Apps/iOS/App/Catalog.swift). It renders the same accessible event diagrams to PNG and keeps their descriptions. Existing rendered diagrams are included. Install `librsvg` for the `rsvg-convert` command if you change a diagram or add a new event. Run `npm run native:catalog` and commit the shared output. Keep the original textures in `public/maps`.

The game keys use topic, answer and sorted option IDs. Keep this combination unique and stable across languages and releases. When introducing an adventure, update the native adventure list and its filters too. App controls use the in-app language preference. System permission prompts and the widget follow the system localization through String Catalogs.

The app's **Prepare planet map** build rule uses macOS `sips` to prepare a PNG for each simulator map. The iOS 27.3 simulator's JPEG decoder repeatedly requested an unsupported RGBA pixel buffer. Device builds use the original JPEGs. Add new source JPEGs to `public/maps`, run `npm run native:prepare` to register them with the build rule, and use `SolarArt.mapURL` in the app. The app and games share a thumbnail cache.

Call `await players.load()` before updating a new `PlayerStore`. A widget discovery received during startup is queued for the saved explorer. SwiftData opens and writes on a separate actor. Tests that reopen a store should first call `await players.waitForPendingSaves()`.

## Verification

Run the [web checks](../README.md#tests) and these checks from the repository root. Replace the simulator name with one from `xcrun simctl list devices available` if needed.

```sh
npm run native:catalog -- --check
swift test -c release --package-path Packages/AstronomyKit
swift test -c release --package-path Packages/SpaceStationKit
npm run native:prepare
xcodebuild test -project Apps/iOS/Whymu.xcodeproj -scheme Whymu \
  -destination 'platform=iOS Simulator,name=iPad Pro 11-inch (M5)' \
  -parallel-testing-enabled NO
```

Repeat with an iPhone destination. When changing the shared atlas, also run the [AnatomyLab2 checks](product/anatomy/lab2.md#verification). Unit tests cover the clock, assets, upgrades, profiles, missions, passport and anatomy. Most UI tests use an in-memory profile store. Cold launches use a temporary SwiftData store and defaults isolated by a test UUID. The UI suites exercise both rooms, the guide, explanation depth, quests, passport, sky, tabletop, events, station views and the widget URL. Inspect the screenshots in Xcode's test report to check the rendered scene behind the labels. Package tests compare astronomical calculations with reference data and exercise provider fallback using simulated responses.

To check a device build without installing or signing it, run the following command.

```sh
xcodebuild build -project Apps/iOS/Whymu.xcodeproj -scheme Whymu \
  -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO
```

On physical devices, check tabletop placement and tracking, heading calibration, denied permissions, haptics, audio, notification delivery, widget updates and optional iCloud sync between two devices. Confirm smooth navigation and thermal behavior on the oldest device you plan to support.

## Console diagnostics

After reproducing a problem in Simulator, inspect the app process. Replace `booted` with the simulator UDID when multiple simulators are running.

```sh
xcrun simctl spawn booted log show --last 5m --style compact \
  --predicate 'process == "Whymu" AND (messageType == error OR messageType == fault)'
```

For a quiet audio check, launch Whymu, enter Anatomy and return to the museum. Open an Órbita fact card without pressing the speaker. Check for `AudioConverterService: -304` during navigation. Then try reading and stopping the card in each language. Check haptic feedback on a physical device.

These messages also occurred in isolation on the iOS 27.3 simulator.

| Minimal example | Console output |
| --- | --- |
| Query `CHHapticEngine.capabilitiesForHardware().supportsHaptics` on iPad Air | The query returned `false` and triggered `AudioConverterService: -304`. |
| Show an empty SceneKit `SCNView` | UIKit reported limited focus caching for `focusItemsInRect:`. |
| Show an empty RealityKit `ARView` | RealityKit reported a missing shader archive and a skybox warning. |
| Add one sphere to the `ARView` | Metal failed to compile `meshShadowCasterProgrammableBlending`. |
| Edit a standalone SwiftUI text field | UIKit logged `UIKBRenderingLog`, `UIScreen` coordinate conversions and keyboard haptic messages. |

On a physical iPad (10th generation), the following checks reproduced five messages without opening either museum room. Run them in order in a fresh process to distinguish startup from asset loading.

| Minimal example | Console output |
| --- | --- |
| Display a SwiftUI `Button` in a `ScrollView` | BoardServices reported a non-launching port for `PointerUI`. The connection then activated. |
| Create an empty `ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)` | RealityKit reported `engine:throttleGhosted.rematerial`, a `VideoLightSpillGenerator` texture failure during prewarming and an environment without a skybox. Prewarming completed. |
| Load a simple USDA cube with `try await Entity(contentsOf: url)` | The USD library reported `TBB Global TLS count`. The cube loaded successfully. |

Check `System gesture gate timed out` separately. Start a fresh process, tap a room as soon as the entrance finishes and repeat with the other room first. Check that the tap gives immediate feedback and that the scene appears. Opening a room programmatically skips the touch interaction. In the guide, switch between Bird and Sheet and verify both rendered poses.

Compare the affected interaction, screenshots and hardware behavior before changing app code. Keep logging enabled so new symbol, texture and persistence failures stay visible.
