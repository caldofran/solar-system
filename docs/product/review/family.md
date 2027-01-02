# Family visit plan

[Build and evidence](README.md) · [Acceptance checks](../product-requirements.md#acceptance-checks) · [Performance](../anatomy/benchmark.md)

**Status** — Internal review only. No participants have been contacted. No observations, specialist sign-off or approval for external testing are on file. Start with the focused Órbita pilot. The two-room beta follows separately. The existing rock weight comparison is distinct from the [Moon phases lesson in Missions](orbita/README.md).

## Órbita pilot

Use [#35](https://github.com/caldofran/Whymu/issues/35) alongside the first development build. Install using the [native guide](../../native.md#install-on-a-physical-device) and a protected test profile. Run [O1–O4 as applicable](../product-requirements.md#native-órbita-pilot). Record the revision, catalogue version, hardware model, OS, orientation, language, offline state and input method. Keep simulator checks separate. Repeat the technical check after each fix.

Once an adult has checked the model and controls, offer one short task. Let the child explore before demonstrating. Stop on request. On another day, observe voluntary replay and ask for a different example. Use the privacy rules below. Record the help needed, what the child could demonstrate and a keep, revise or pause decision for each lesson.

| Lesson | Español / English | Device run | Observation and next decision |
| --- | --- | --- | --- |
| O1 · Day and night | Haz que sea medianoche en el faro. ¿Qué verá la casa? / Make it midnight at the lighthouse. What will the house see? | Pending | Unobserved |
| O2 · Moon | Encuentra otra posición donde veamos medio disco brillante. / Find another position where half the disc looks bright. | Pending | Unobserved |
| O3 · Saturn | Esconde los anillos y recupéralos. ¿Puedes hacerlo con una tapa? / Hide the rings and bring them back. Can you do it with a lid? | Pending | Unobserved |

Pause a misleading model or a build that loses data. If a gesture consistently needs help, revise it and repeat the same task. Choose the next lesson only after reviewing the three outcomes.

## Prepare the private installation · #15

1. Use the same reviewed source revision and generated catalogue for each run. Record the short revision, scheme, marketing version, build number, iPad generation and OS. Check the [release review](release.md) before sharing any build. Resolve unverified assets or replace them and repeat the checks. Use the [native guide](../../native.md#build-the-native-app) and the **Whymu** scheme. AnatomyLab has a different identity and cannot exercise profiles or the entrance.
2. Keep optional sync off. Use a dedicated test device and fictional explorers only. For an update, record each explorer's language setting, medal, open quest and discoveries with a private checklist. Language is shared across the device. Archive the known working build and take an approved recoverable backup of its data before testing any upgrade. Check restoration on test data first. Never send a family database to GitHub.
3. Keep the team, app identifier and store unchanged. Install over the old build without deleting it. Confirm the selected explorer and both sets of discoveries before new play. If the upgrade fails, stop writing, preserve the affected store privately and reproduce on synthetic data. See the [rollback limits](../upgrade.md). An older binary can discard newer progress on save.
4. On the reference iPad start offline after installation. Keep camera, location, motion and notification requests optional. Run the entire [matrix](README.md) twice with different languages and orientations. Background for 30 seconds in each room. Reopen, switch explorers and try the widget before and after reconnecting. Check for duplicate discoveries. Keep the build on hold after any loss, crash, misleading scientific claim or failed performance limit.

## Observe two separate days · #16

An adult can run this after the private build passes. Use the family's preferred language. Keep sessions short. Give the first prompt and let the visitor choose. Offer the second prompt only if the child wants help. Stop when they want to stop. On a later day make the same build available without asking them to play. Record whether a return was voluntary or prompted.

| Moment | Español | English |
| --- | --- | --- |
| First action | Enséñame algo que puedas cambiar. | Show me something you can change. |
| Optional clue | ¿Ves algún botón que puedas probar? | Can you see a button you could try? |
| Explain | ¿Qué cambió? ¿Qué siguió igual? | What changed? What stayed the same? |
| Return | ¿Puedes volver a mostrarme tu descubrimiento? | Can you show me your discovery again? |
| Later comparison | ¿Qué le pasa a la misma roca en la Luna? ¿Qué falta en el dibujo? | What happens to the same rock on the Moon? What is missing from the picture? |

Keep raw observations private. Collect no real names, voices, images, dates of birth, account information or verbatim child quotes. Share only aggregate task outcomes where a household cannot be identified. Use a single row per room and build.

| Room | First action and help | Voluntary replay | Change explained | Decision and repeat task |
| --- | --- | --- | --- | --- |
| Órbita | Unobserved | Unknown | Unknown | Await visit. Reopen the Moon and change time. |
| Anatomy | Unobserved | Unknown | Unknown | Await visit. Move the elbow and compare both bones. |

Continue a room if a visitor can enter, change the scene, explain it and later return voluntarily with no blocking failure. Revise the first confusing control if help is repeatedly needed. Retest that one task before changing another variable. Pause if the app loses data or the demonstration teaches a misconception. Do not infer a preference from a simulator run.

## Next exhibit · #20

**Defer selection.** No family questions have been collected. The arm is the only inspected subset. No organ animation, review time, vendor spend or hardware allowance has been approved. These are comparison prompts for the next visit.

| Option | Question to listen for | Smallest useful interaction | Asset, review and performance risk |
| --- | --- | --- | --- |
| Breathing | What moves as I breathe? | Compare two still states with one control | Need rights to compatible views and a reviewer for the diaphragm and chest. Test a two-state deformation before any continuous animation. |
| Circulation | Where does blood go next? | Trace one route and reverse the replay | Need an aligned heart and vessel subset, a checked route and direction labels beyond colour. Measure animation and picking on thin paths. |
| Digestion | Where does food go? | Follow a sequence, pause and go back | Need several aligned organs and checked sequence and time labels. Measure occlusion, asset size and selection before adding layers. |

Reopen the choice after the repeat visit and the first physical arm budget. Compare anonymized questions, obtain a sample and an estimate for asset work and bilingual review, then repeat A, L and T checks for the smallest candidate. If no question stands out, improve the existing visit first.

## External pilot instructions · #22

Draft for adults only. Before sending, assign a support owner and private contact address, obtain distribution approval, verify [external beta review](https://developer.apple.com/help/app-store-connect/test-a-beta-version/invite-external-testers/) and get permission to contact each adult. Explain [TestFlight data and withdrawal](https://testflight.apple.com/) before enrollment. Apple can share tester details, usage, feedback and crash reports with developers. Keep them out of public issues.

| Español | English |
| --- | --- |
| Un adulto instala TestFlight y acepta la invitación en el iPad de prueba. Comprueba el número de versión antes de abrir Whymu. Usa apodos inventados y deja la sincronización apagada. | An adult installs TestFlight and accepts the invitation on the test iPad. Check the build number before opening Whymu. Use made-up nicknames and leave sync off. |
| Prueba una sala sin instrucciones. Vuelve al museo y abre la otra. Puedes omitir permisos y parar cuando quieras. | Try one room without instructions. Return to the museum and open the other. You can skip permissions and stop at any time. |
| Envía por el canal privado de la prueba solo la versión, la tarea, qué esperabas y qué pasó. Evita fotos, capturas, grabaciones, nombres y frases del menor. | Use the private feedback channel for the build number, task, expected result and what happened. Leave out photos, screenshots, recordings, names and the child's words. |
| Para salir, abre Whymu en TestFlight y elige Dejar de probar en la información de la app. Pide al responsable que retire tus datos de contacto. Antes de borrar la app, consulta cómo conservar el progreso local. | To leave, select Whymu in TestFlight and choose Stop Testing under App Information. Ask the organizer to remove your contact details. Check how to preserve local progress before deleting the app. |

Repeat the same build checks with a family unfamiliar with development. Record independent setup, first visit, voluntary replay, explanation, performance and access barriers. Treat safety, data loss, incorrect science, inaccessible core actions, licensing issues and crashes as blockers. Track optional polish separately. Each fix needs the affected build, a corrected build and the repeated task outcome before reconsidering release.
