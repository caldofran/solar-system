# Whymu · two-room review

[Run the app](../../native.md#build-the-native-app) · [Requirements](../product-requirements.md) · [Family protocol](family.md) · [Distribution review](release.md)

**Internal simulator review.** Start the **Whymu** scheme. **AnatomyLab2** opens the standalone atlas and **AnatomyLab** opens the isolated arm. The web client opens Órbita. Keep the existing app identifier when installing over an Órbita test copy.

## Native Órbita pilot

The [installation guide and simulator gallery](orbita/README.md) cover the three experiments in Missions. Keep the [physical checks and family observations](family.md#órbita-pilot) separate from the automated results below.

## Five things to try

1. Tap **Pliegue**. Turn the bird into a sheet and fold it again. Hide the guide and enter a room by tapping its diorama. Use **Museo / Museum** to return.
2. Choose a fictional explorer. Visit **Órbita → Astros / Objects → Saturno / Saturn**. Change time and return to the entrance. The astronomy clock belongs to this room.
3. Open **Anatomía / Anatomy**. Hide a layer, select a part and try the heart comparison. Open **Brazo derecho / Right arm**. Bend the elbow and hide muscles. Go back to the atlas, end the comparison and reopen the arm. Check each view recovers its own selection and layers.
4. Pick **Explora / Explore**. Predict what will move. Compare two poses, pause the challenge and change language. Resume, ask for a clue and retry. Switch explorers to check whose explanation and pose are restored.
5. In **Pasaporte / Passport**, reopen Saturn and the elbow. Predict how the same rock would feel on the Moon. Reset and try another prediction. Replaying a discovery should leave one entry.

## Atlas integration · 29 December 2026

The [Whymu visit tests](../../../Apps/iOS/UITests/AnatomyVisitTests.swift) cover both orientations, profile changes, language changes and a return from the arm during a heart comparison. The [passport test](../../../Apps/iOS/UITests/PassportUITests.swift) reopens the arm at 60° and returns to the atlas. All 15 focused unit and UI checks passed on the 10th-generation iPad simulator running 27.3. The portrait navigation check also passed on the iPhone 17e simulator. The unsigned Release app contained one copy each of the atlas, its manifest, the arm and the shared catalogue.

On a physical iPad, compare the [standalone viewer](../anatomy/lab2.md) with the same layers in Whymu. Check loading time, memory after repeated switches to the arm, touch selection and keyboard focus.

## Build and evidence from 28 December

The results below predate the [integrated atlas](../anatomy/visit.md). Use the current visit above to check the new build.

Working tree based on `8ee113e`, Xcode 27.3 (27C47), Whymu 1.0.0 (1), `org.caldofran.Orbita`. These version fields are inherited from the project. Identify this review by the build and resources together. Repeat the checks against a pinned revision before sharing an installation.

The arm64 Debug library on the iPad Air 11-inch (M4) simulator has UUID `6A3E38EF-794E-3CA0-8FF2-DC443ACA1EB0`. The unsigned Release executable has UUID `3B4A51A9-9F18-3106-A285-05AEB0D33F17`. Both Whymu and AnatomyLab built for generic iOS with signing disabled. The two privacy manifests parsed in the Release app and widget and matched their sources. The following two inputs also matched their bundled copies.

| Bundled input | SHA-256 |
| --- | --- |
| [Catalogue](../../../Shared/Content/catalog.json) | `a84c6055100f05853c1b30f91405d64c09291875803a05f5d1861b25ac6b1158` |
| [Right arm](../../../Apps/iOS/AnatomyLab/Arm.json) | `96ddafa8572c3d28efb19735846b2be12aa65b43764361f8a0c2d755b56bed49` |

Use the [native checks](../../native.md#verification) and [UI test cases](../../../Apps/iOS/UITests). Simulator evidence below is from runtime 27.3. All profiles are fictional. No physical iPad, participant, signed pilot or live sync result is included.

* **Shared and web** — 17 Node checks passed, the catalogue matched and the production build succeeded. Vite reported browser externalization warnings from satellite.js and a chunk size warning. Chromium and WebKit passed the Órbita browser suite using an iPad profile. These runs cover the web client only.
* **Models and packages** — 3 geometry checks, 5 AstronomyKit tests and 8 SpaceStationKit tests passed. Each of the iPad 10 and iPhone 17e simulators passed 10 unit and 4 visit tests in AnatomyLab. A normalized slider adjustment missed the midpoint on the smaller phone. The repeat used direct drags and verified both the midpoint range and 100° endpoint. See the [separate simulator measurements](../anatomy/benchmark.md) for the two performance tests.
* **Whymu** — The final iPad Air 11-inch (M4) run passed 7 XCTest unit tests, 17 Swift Testing tests and 21 UI tests. The hardware keyboard check was skipped. The iPad Air 13-inch run passed every other visit and failed the earlier Command–[ check. On iPad 10 and iPhone 17 the focused repeats passed the accessible visit and offline relaunch. The iPhone 17 repeat also passed the two-profile passport visit. Both focused runs skipped the keyboard check. The iPhone 17e passed the offline and passport checks.

| Check | Evidence and repeat task | Still to check |
| --- | --- | --- |
| M1 · #9 | Repeated touch entry and return, portrait and landscape, Pliegue folding and hiding, language and background restoration. The tall layout now requires portrait orientation. | Check focus on return with a keyboard, pointer and VoiceOver. Inspect scene retention during the ten-minute loop. |
| M2 · #8 | On a dedicated iPad 10 simulator, installed over the earlier build with two synthetic v1 rows, sync off. The selected explorer and English returned. Both decoded payloads matched after relaunch. [Upgrade tests](../upgrade.md) write and reopen the store and simulate sync conflicts. | Signed update and rollback with a protected test copy, sync between devices. |
| M3 · #10 | Planets, clock, missions, events, sky and tabletop previews. Cold `orbita://iss` restored English and credited only the selected explorer. The warm route now dismisses the ground track. | Listen to cards in both languages and launch with an installed widget. |
| A1 · #11 | Select the arm on the diagram and by name. Check zoom bounds, same-point picking through hidden muscles, shell selection and return with the same visible parts. [Model scope and credits](../anatomy/realitykit.md). | Physical picking, load and memory. Detailed anatomy outside the right arm is excluded. |
| A2 · #6–7 | Replay, pause, layer changes, slow motion and recovery in the isolated study. A saved pose is bounded before use. [Movement limitations](../anatomy/elbow.md). | Specialist review of axis and deformation, including overlaps. |
| A3 · #13 | Predict, pause, switch language, resume, compare, ask for a clue, retry and finish. Swap explorers at 60° and restore the first challenge. Check duplicate completion in the store. | Observe whether a child can explain the change independently. |
| L1 · #12, #17 | [Arm prompts](../anatomy/visit.md) and shared catalogue parity. Depth and pose follow the explorer. An older profile defaults to Discover. Investigate is provisional. | Listen to both voices, check pronunciation, compare meanings and obtain science review. |
| L2 · #14 | Larger text, muted effects, reduced motion and labelled controls. On iPad Air 13 the 25° step, biceps, Explore, language change, hiding muscles and return worked together. | VoiceOver reading order, visible focus, rendered contrast, switch access and complete keyboard and pointer visits in ES and EN. |
| T1 · #10, #15 | On iPhone 17e a simulated offline ISS refresh with an empty cache displayed the example disclosure at a historic date. After a cold relaunch, English and 10° returned. Sky and tabletop previews ran without permission prompts. | Full visit in airplane mode, reconnection, denied permissions, offline voices and progress after reconnecting. |
| T2 · #7, #15 | [Simulator measurements and proposed limits](../anatomy/benchmark.md) include a pause and resume check. Fixed the XCTest stop condition and repeated the measurements. | Physical iPad 10 frame delivery, footprint, heat and recovery. Hardware qualification is open. |

## Access checks · #14

The initial test tapped the settings row instead of the sound switch. After targeting the switch, the test exposed a second issue. The Next pose target measured 33.5 points high. The motion controls now use the entire framed rectangle for interactions and accessibility. The same test passed its 44-point minimum and the subsequent steps. On smaller phones a large swipe skipped the challenge button. Bounded drags let the test finish the challenge and revisit both discoveries under the correct profile.

**Keyboard result remains open.** Simulator automation failed to return from Órbita with Escape and Command–[. The first responder trace showed no Escape event delivered to the viewport. Touch return passed. Run `MuseumUITests/testHardwareKeysReturnToLobbyFromBothRooms` with `WHYMU_TEST_HARDWARE_KEYS=1` in the UI test runner environment on a simulator with keyboard input. The default suite reports a skip. Repeat both shortcuts manually from each room and check that Escape closes an open detail first.

Repeat the five actions above in each language with VoiceOver. Start in portrait and rotate to landscape inside a room. Check that the selected explorer and room are announced. After closing each sheet, confirm that focus returns to its opener. On returning to the entrance, check the last room. Compare the selected layer, spoken observation, angle, prediction and feedback with the visible state. Confirm that hiding the selected muscle clears its selection and focus moves to an available control. Repeat without sound using the visible text alone.

With Reduce Motion and larger text, choose the arm by name. Use **Siguiente postura / Next pose** instead of dragging. Check for 25°, then select the biceps by name, choose Explore, change language and hide the muscles. Confirm that 25° remains. Compare the starting and bent poses using buttons. Repeat the path with Full Keyboard Access and with a pointer, including the language menu, narration and return to the body. Record the first unreachable or clipped element and the step needed to reach it.

Static contrast spot check using the declared sRGB channels and relative luminance. Lobby ink on the wall is 11.42 to 1 and secondary ink is 6.73 to 1. Arm ink on paper is 13.11 to 1 and white on the blue action is 8.84 to 1. Órbita aqua against its base panel is 11.15 to 1. The actual panel uses translucent material. Recheck rendered text on the brightest planet, focus outlines, disabled states and system contrast settings before signing off.

## Decisions awaiting review

| Issues | Current decision | What would change it |
| --- | --- | --- |
| #15–16 | Keep the installation private. [Update, recovery and bilingual observations](family.md) are ready. No family visits have taken place. | Clear rights, science, access and hardware checks, then observe visits on different days. |
| #17–19 | Try the room preferences, passport and [Earth–Moon comparison](../experiment.md) locally. The question is a design suggestion. | Ask visitors to reopen a discovery, explain the comparison and show what the drawing leaves out. Use that evidence to keep or change the experiment. |
| #20 | [Defer a third anatomy activity](family.md). | Compare family questions about breathing, circulation and digestion with available assets, review cost and the measured iPad budget. |
| #21–22 | [Review assets, privacy and permissions](release.md). Pilot instructions are a draft. | Resolve open rights, support and accessibility findings and obtain approval before contacting anyone or sharing a build. |
| #23–25 | Hold release. [Funding options, release risks and submission checklist](release.md) are documented. | Resolve pilot blockers, qualify one identified candidate, decide the name and funding, then record explicit distribution approval. |
