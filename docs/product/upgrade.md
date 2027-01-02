# Upgrading from Órbita

The museum release uses the same application identity and reads the Órbita profile payload in place. The visible app name is Whymu. Use the same bundle identifier and signing team when installing an update.

| What the existing installation uses | Name or key |
| --- | --- |
| Application bundle ID | `org.caldofran.Orbita` unless overridden by the installation |
| Widget bundle ID and widget kind | The app ID with `.StationWidget` appended, and `orbita.station` |
| Widget route | `orbita://iss` |
| SwiftData configuration and row | `OrbitaExplorers` stores a `LocalExplorer` row with a UUID and JSON payload |
| Active explorer in app defaults | `orbita.activeExplorer` |
| Opt-in sync and account consent | `orbita.explorerCloudSync` and `orbita.explorerCloudAccount` |
| Synced profile | `orbita.explorer.v1.<UUID>` in the existing iCloud key-value store |
| Shared language | `english` |
| Museum guide preference | `museum.showGuide` |
| Órbita settings | `labels`, `paths`, `belt`, `proportional`, `effects`, `haptics` |
| ISS element cache | `orbita.station.feed.v1` in each bundle’s own defaults |

The profile keeps its UUID, creation and identity edit dates, nickname, avatar, discoveries, event visits, stars, medals and quiz runs. Field quests can still read earlier discoveries and event visits to continue a checklist. The widget credits the saved explorer even when it opens before profile loading finishes. Reopening its link keeps one ISS discovery.

The optional `museum` payload holds per-room depth, elbow pose and completed activity IDs. Old profiles start at Discover in each room. Discover and Explore are available in both rooms. The arm also offers Investigate as a prediction and comparison challenge. The latest edit wins independently for each room and for the saved pose. The edit values break ties deterministically. Completed activities form a set, and can be replayed without adding Órbita stars or affecting the explorer’s level.

## Órbita lesson data

Each explorer can have a local `lessons` dictionary keyed by activity ID. Each entry holds the active attempt, the most recent resolution and an optional saved comparison. The UUID of the attempt ties the resolution to its evidence. Replaying keeps the saved comparison. Removing it keeps the resolution. A failed write offers a retry without confirming success.

The [activity scripts](../../src/lessons.ts) supply versioned bilingual text. The store saves IDs and model positions. It leaves out localized titles and device coordinates. Only completed IDs join the existing museum activity set in optional sync. Drafts, predictions and evidence stay on the original device. Older clients can discard these local fields when they rewrite the payload. Keep a recoverable test copy before rolling back.

## Repeat the upgrade checks

1. Use the [simulator verification commands](../native.md#verification) with `-only-testing:WhymuTests/UpgradeTests`. The two fictional v1 JSON payloads in [UpgradeTests.swift](../../Apps/iOS/Tests/UpgradeTests.swift) seed a disk-backed store. The tests reopen it, route a startup discovery to the active explorer, check medals and unfinished work, and read the updated payload through the v1 field layout.
2. The same suite uses an in-memory iCloud substitute. It checks an old device saving new Órbita progress while the museum device is offline and verifies the merged legacy and museum data.
3. Use `-only-testing:WhymuUITests/PassportUITests` to repeat the passport visits and experiment on a simulator. The UI tests start with an isolated in-memory store. A future signed upgrade rehearsal needs a copy of representative data and the original signing identity.

## Rollback rehearsal

Use an isolated simulator or a disposable copy of a test container with fictional data. Keep a snapshot of the app data before the upgrade, including the SwiftData store and sidecar files and the app’s defaults. Keep the matching Órbita build and the identity that originally installed it. Leave cloud sync off during rollback rehearsal so the copy stays isolated.

The prior payload reader uses the original fields and ignores the new museum field. An earlier build can rewrite a profile with its original fields alone, which drops the new depth, pose and activities from that copy. Preserve the upgraded container too if a return to the newer build must recover them. Before using a signed rollback, verify the earlier build opens the copied store and the original profile, medals and quiz state are available.
