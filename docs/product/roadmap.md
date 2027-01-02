# Whymu roadmap

[Vision](vision.md) · [Learning principles](educational-principles.md) · [Family beta requirements](product-requirements.md) · [GitHub issues](https://github.com/caldofran/Whymu/issues?q=is%3Aissue%20label%3Awhymu)

**[Test the three native lessons](review/orbita/README.md).** Begin with [#32 · Day and night](https://github.com/caldofran/Whymu/issues/32) on a physical iPad. Keep the existing entrance, free map, profiles, adventures, widget and Anatomy available throughout the pilot.

## Order of work

[Priority milestone · Órbita on iPad](https://github.com/caldofran/Whymu/milestone/9) · [Solar system curriculum](orbita/README.md) · [Laboratorio implementation](../design/implementation.md) · [Pilot checks](product-requirements.md#native-órbita-pilot)

| Order | Independently testable delivery | What a child should be able to show |
| --- | --- | --- |
| 1 · [#32](https://github.com/caldofran/Whymu/issues/32) | [Day and night](orbita/luz.md#la-casa) from Órbita → Missions. Rotate a globe under a fixed Sun. | Make it midnight at the lighthouse and predict daylight at the opposite house. |
| 2 · [#33](https://github.com/caldofran/Whymu/issues/33) | [Moon phases](orbita/visita.md) with two linked views. Move the Moon while the sunlight direction stays fixed. | Find both half-disc positions and explain why Earth's shadow is unnecessary. |
| 3 · [#34](https://github.com/caldofran/Whymu/issues/34) | [Saturn edge-on](orbita/saturno.md#de-canto) with a synchronized coin. Move only the viewpoint. | Hide and recover the rings from below, then show the effect with a lid. |
| From the first build · [#35](https://github.com/caldofran/Whymu/issues/35) | [Record each device visit](review/family.md#órbita-pilot) as the lessons land. Separate hardware observations from automated runs. | Demonstrate a finding to someone else and try again on a later visit. Record keep, revise or pause for each model. |

Start testing each lesson without waiting for the next one. Use the same small set of bilingual controls, reversible exploration, independent challenge and optional saved finding. Leave the other 27 proposed levels, full navigation redesign and additional Anatomy assets for a decision based on observations. A simulator pass can support development while the physical check stays open.

## Milestones

The numbered milestones keep their original GitHub links. They group related work and carry no promised release dates. The new pilot takes priority over the remaining museum work. The [review report](review/README.md) distinguishes delivered features from missing evidence.

| Milestone | Current state | Remaining decision or check |
| --- | --- | --- |
| [0.1 · Museum prototype](https://github.com/caldofran/Whymu/milestone/1) | Closed design study, #1–3. The museum uses dioramas and Pliegue. | Carry the physical first visit into #9 and #15. Laboratorio guides future screens. |
| [0.2 · Arm performance on iPad](https://github.com/caldofran/Whymu/milestone/2) | #4–6 delivered the arm study. #7 is independent of the Órbita pilot. | Measure the arm on hardware, review science and rights, then decide whether to expand. |
| [0.3 · Museum and Órbita compatibility](https://github.com/caldofran/Whymu/milestone/3) | Both rooms are reachable. #8–10 protect existing installations. | Check signed upgrades, two profiles, focus, scene disposal, narration and widget routing on device. |
| [0.4 · Anatomy validation](https://github.com/caldofran/Whymu/milestone/4) | The atlas, arm and optional challenge are integrated. | #11–13 cover physical selection, performance, scientific review, narration and independent explanation. |
| [0.5 · Family beta](https://github.com/caldofran/Whymu/milestone/5) | Broader two-room visit after #35 and the device checks above. | #14–16 verify access, offline use and recovery for both rooms and retained lessons. Observe repeat visits and decide what to improve. |
| [0.8 · Learning paths and findings](https://github.com/caldofran/Whymu/milestone/6) | Depth, passport and the rock comparison have early implementations. | Use #35 and #16 to select further content. Validate preferences, replay and the cross-room experiment in #17–19. Select or defer the next Anatomy exhibit in #20. |
| [0.9 · Wider family pilot](https://github.com/caldofran/Whymu/milestone/7) | External testing remains on hold. | #21–23 review science, rights, privacy and access, then run an approved pilot and qualify the candidate. |
| [1.0 · App Store decision](https://github.com/caldofran/Whymu/milestone/8) | No distribution decision yet. | #24–25 review name, costs, support and pricing. Prepare bilingual materials if approved. Distribution needs explicit approval. |

## Museum prototype

The [entrance study](entrance/README.md) led to touchable 3D dioramas and the Pliegue identity. The [bilingual prototype](entrance/pliegue/README.md) uses folded paper and wood in the lobby. Inside each room the material and lighting serve the observation. The guide is optional. The native review build opens the museum. The web client opens Órbita.

The [review report for #7–25](review/README.md) tracks what can be tested locally. The two rooms share navigation and profiles. The [body atlas](anatomy/lab2.md) and moving arm now share a [room](anatomy/visit.md). Both still need a [physical performance check](anatomy/benchmark.md) in Whymu. The passport, Investigate and the Moon comparison are reversible experiments pending [family observations](review/family.md). Further anatomical assets and [distribution](review/release.md) remain on hold.

| Issue | Decision or next check |
| --- | --- |
| [#1 · Entrance](https://github.com/caldofran/Whymu/issues/1) | Chosen after comparing three routes. Tap the model or label once to enter. Return in one tap with focus restored. |
| [#2 · Identity](https://github.com/caldofran/Whymu/issues/2) | Chosen after comparing Taller and Lumen, then [three Taller variants](entrance/taller/README.md). Use Pliegue, a folded-paper kingfisher, with optional [reactions](entrance/pliegue/README.md#reactions-to-discoveries). |
| [#3 · Test the entrance on iPad](https://github.com/caldofran/Whymu/issues/3) | Prototype issue closed by request. The [first visit and M1 checks](entrance/pliegue/first-visit.md) on physical hardware remain pending. Record the observation and repeat result before claiming validation. |
| [#4 · Compare anatomical models](https://github.com/caldofran/Whymu/issues/4) | [Arm sample and rights review](anatomy/README.md). Use eight BodyParts3D meshes for selection. Start with the three bones if necessary. No purchase proposed. |
| [#5 · Prototype arm selection and layers](https://github.com/caldofran/Whymu/issues/5) | [AnatomyLab](anatomy/realitykit.md) isolates the right arm in RealityKit. Inspect bones, muscles and an illustrative surface using the model or the bilingual list. |
| [#6 · Control elbow motion](https://github.com/caldofran/Whymu/issues/6) | [Elbow demonstration](anatomy/elbow.md) with one pose across layers, manual controls and slow replay. Specialist review of the axis and soft tissues remains open. |
| [#7 · Measure performance](https://github.com/caldofran/Whymu/issues/7) | [Proposed limits and physical run](anatomy/benchmark.md). Keep simulator observations separate. |
| [#8 · Protect existing progress](https://github.com/caldofran/Whymu/issues/8) | [Synthetic profiles and repeatable upgrade checks](upgrade.md). |

## Keeping the plan useful

GitHub tracks owners, dependencies, progress and test evidence. Close issues against their acceptance checks. Update this document when the intended outcome or sequence changes. Record any change to the beta scope against its [requirements](product-requirements.md). Use anonymous findings in the public repository.
