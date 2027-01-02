import SwiftUI

struct LessonScreen: View {
    let lesson: LessonID
    let owner: UUID
    let passport: Bool
    @Environment(PlayerStore.self) private var players
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var type
    @AppStorage("english") private var english = false
    @State private var attempt: LessonAttempt
    @State private var reviewing: Bool
    @State private var modelRequest = 0
    @State private var leaveUnsaved = false
    @State private var preview: Double?
    @State private var profiles = false
    @State private var writing = false
    @State private var failed: Operation?
    @State private var confirmRemoval = false
    @State private var showing = false

    enum Operation { case draft, resolve, save, remove }

    init(lesson: LessonID, owner: UUID, progress: LessonProgress, passport: Bool) {
        self.lesson = lesson
        self.owner = owner
        self.passport = passport
        _reviewing = State(initialValue: passport)
        if let draft = progress.attempt, draft.version == lesson.version, draft.activityID == lesson.id,
           lesson.valid(draft.exploration), lesson.valid(draft.answer),
           draft.phase != .finding || progress.resolution != nil {
            _attempt = State(initialValue: draft)
        } else {
            _attempt = State(initialValue: LessonAttempt(lesson))
        }
    }

    private var words: LessonContent.Script { lesson.words(english) }
    private var phase: LessonPhase { reviewing ? .finding : attempt.phase }
    private var progress: LessonProgress { players.lesson(lesson) }
    private var evidence: LessonEvidence? { reviewing ? progress.saved : progress.resolution }
    private var origin: String {
        if passport { return english ? "Passport" : "Pasaporte" }
        return english ? "Missions" : "Misiones"
    }

    var body: some View {
        // Remove the profile and prediction from the hierarchy during a private replay.
        if showing, let evidence {
            ShowFinding(lesson: lesson, evidence: evidence, english: english) { showing = false }
        } else {
            visit
        }
    }

    private var visit: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let wide = width >= 1024 && type <= .xxLarge
            let inset: CGFloat = wide ? 42 : width >= 744 ? 32 : width >= 480 ? 24 : 18
            let height = min(540, max(width < 480 ? 330 : 406, min(width * 0.84, proxy.size.height - 284)))
            VStack(spacing: 12) {
                LessonHeader(back: origin, phase: phase, english: english, profile: players.activeName,
                             onBack: { if failed != nil { leaveUnsaved = true } else { dismiss() } },
                             onLanguage: { english.toggle() },
                             onProfile: { if failed == nil { profiles = true } })
                    .disabled(writing)
                if let failed {
                    Button(english ? "Couldn’t save. Retry" : "No se pudo guardar. Reintentar") {
                        persist(failed)
                    }
                    .buttonStyle(LabButtonStyle())
                    .accessibilityIdentifier("lesson.retry")
                }
                ScrollViewReader { reader in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            if phase != .finding {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("ÓRBITA").font(Lab.font("category")).tracking(1.6).foregroundStyle(Lab.action)
                                    Text(phase == .explore ? words.title : words.challenge)
                                        .font(Lab.font(wide ? "title" : "section"))
                                        .accessibilityAddTraits(.isHeader)
                                }
                            }
                            let layout = wide ? AnyLayout(HStackLayout(alignment: .top, spacing: 32)) :
                                AnyLayout(VStackLayout(alignment: .leading, spacing: 20))
                            layout {
                                if phase == .finding, let evidence {
                                    FindingCard(lesson: lesson, evidence: evidence, english: english, height: height)
                                        .id(evidence.id)
                                    finding(evidence).frame(width: wide ? min(width * 0.36, 386) : nil)
                                } else {
                                    model(height).id("model")
                                    guide.frame(width: wide ? min(width * 0.34, 386) : nil)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 28)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .id(phase)
                    .allowsHitTesting(!writing)
                    .disabled(profiles || failed != nil)
                    .onChange(of: modelRequest) {
                        if !wide { reader.scrollTo("model", anchor: .top) }
                    }
                }
            }
            .accessibilityHidden(profiles)
            .padding(.horizontal, inset)
            .padding(.top, 8)
        }
        .foregroundStyle(Lab.label)
        .font(Lab.font("body"))
        .confirmationDialog(english ? "Leave without saving this change?" : "¿Salir sin guardar este cambio?",
                            isPresented: $leaveUnsaved, titleVisibility: .visible) {
            Button(english ? "Leave" : "Salir", role: .destructive) { dismiss() }
        }
        .sheet(isPresented: $profiles) { ProfilePicker(english: english) }
        .confirmationDialog(english ? "Remove from saved findings?" : "¿Quitar de mis hallazgos?",
                            isPresented: $confirmRemoval, titleVisibility: .visible) {
            Button(english ? "Remove" : "Quitar", role: .destructive) { persist(.remove) }
        } message: {
            Text(english ? "You keep your progress." : "Conservarás tu progreso.")
        }
        .onChange(of: scenePhase) { _, value in
            if value == .background && phase != .finding && !writing && failed == nil { persist(.draft) }
        }
    }

    private func model(_ height: CGFloat) -> some View {
        VStack(spacing: 16) {
            ExperimentCanvas(label: modelLabel, caption: words.caption, reset: {
                attempt.reset(lesson)
                persist(.draft)
            }, english: english) {
                LessonModel(lesson: lesson, position: attempt.position, covered: attempt.covered,
                            english: english, firstCrossing: attempt.firstCrossing, preview: $preview,
                            direction: attempt.direction, challenge: phase == .challenge,
                            onDirection: { attempt.direction = $0 }, onMove: move)
            }
            .frame(height: type.isAccessibilitySize ? height + 160 : height)
            if lesson == .rings {
                RingsControl(position: attempt.position, firstCrossing: attempt.firstCrossing,
                             english: english, preview: $preview, onMove: move)
            } else {
                ModelControl(lesson: lesson, attempt: attempt, english: english, move: move)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var modelLabel: String {
        if attempt.covered {
            return lesson == .home ? (english ? "House position" : "Posición de la casa")
                : (english ? "Moon position" : "Posición de la Luna")
        }
        return lesson.label(preview ?? attempt.position, english: english)
    }

    private var guide: some View {
        VStack(alignment: .leading, spacing: 16) {
            if phase == .explore {
                GuidePanel(title: words.question, text: observationText, action: lesson.observed(attempt) ? nil : words.action, english: english)
                if let question = words.prediction, attempt.position == (lesson == .rings ? 50 : lesson.initial) {
                    prediction(question)
                }
                Button {
                    move(demoPosition)
                    modelRequest += 1
                } label: {
                    Label(demoTitle, systemImage: "play.fill")
                }
                .buttonStyle(LabButtonStyle())
                .accessibilityIdentifier("lesson.demo")
                if lesson.observed(attempt) || attempt.startedChallenge {
                    Button {
                        attempt.startedChallenge = true
                        attempt.phase = .challenge
                        persist(.draft)
                    } label: {
                        Label(attempt.startedChallenge ? (english ? "Back to challenge" : "Volver al reto") :
                                (english ? "Try the challenge" : "Probar el reto"), systemImage: "arrow.right")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(LabButtonStyle(primary: true))
                    .accessibilityIdentifier("lesson.challenge")
                }
            } else {
                challenge
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var demoPosition: Double {
        if lesson == .rings { return attempt.position == 50 ? 100 : 50 }
        return attempt.position == lesson.reference ? lesson.initial : lesson.reference
    }

    private var demoTitle: String {
        let back = attempt.position == lesson.reference
        switch lesson {
        case .home:
            return back ? (english ? "Back to noon" : "Volver al mediodía") :
                          (english ? "Show me midnight" : "Ver la medianoche")
        case .rings:
            return back ? (english ? "Look from below" : "Mirar desde abajo") :
                          (english ? "Look edge-on" : "Mirar de canto")
        case .moon:
            return back ? (english ? "Back to first quarter" : "Volver al cuarto creciente") :
                          (english ? "Show full Moon" : "Ver la luna llena")
        }
    }

    private var observationText: String {
        var key = lesson.observation(attempt.position)
        if key == "full", let prediction = attempt.prediction {
            key += prediction == "half" ? "Half" : "Whole"
        }
        if key == "below", let prediction = attempt.prediction {
            key += prediction == "line" ? "Line" : "Oval"
        }
        return words.observations[key] ?? ""
    }

    private func prediction(_ question: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(question).font(Lab.font("control"))
            ChoiceGroup(options: lesson == .rings ? [
                LessonOption(id: "line", title: words.options["line"]!, symbol: "minus"),
                LessonOption(id: "oval", title: words.options["oval"]!, symbol: "oval")
            ] : [
                LessonOption(id: "half", title: words.options["half"]!, symbol: "circle.lefthalf.filled"),
                LessonOption(id: "whole", title: words.options["whole"]!, symbol: "circle.fill")
            ], selection: attempt.prediction) { prediction in
                attempt.prediction = prediction
                persist(.draft)
            }
            Button(english ? "Skip prediction" : "Seguir sin elegir") {
                attempt.prediction = nil
                move(demoPosition)
                modelRequest += 1
            }
            .font(Lab.font("control"))
            .foregroundStyle(Lab.action)
            .frame(minHeight: 44)
            .accessibilityIdentifier("lesson.skip")
        }
    }

    @ViewBuilder private var challenge: some View {
        let feedback = attempt.checked ? words.feedback[lesson.feedback(attempt)] : nil
        let instruction = lesson == .rings
            ? (english ? "Move your viewpoint. Watch the coin." : "Mueve tu punto de vista. Mira la moneda.")
            : lesson == .home
            ? (english ? "Turn Earth. Pick a sky for the house." : "Gira la Tierra. Elige un cielo para la casa.")
            : (english ? "Move the Moon, then check behind the curtain." : "Mueve la Luna. Después comprueba qué hay tras la cortina.")
        GuidePanel(title: english ? "What do you think?" : "¿Qué crees?",
                   text: feedback ?? instruction,
                   action: attempt.hints > 0 ? words.hints[min(2, attempt.hints) - 1] : nil, english: english, spokenPrompt: words.challenge)
        if lesson == .home {
            ChoiceGroup(options: [
                LessonOption(id: "day", title: words.options["day"]!, symbol: "sun.max.fill"),
                LessonOption(id: "night", title: words.options["night"]!, symbol: "moon.stars.fill")
            ], selection: attempt.choice) { choice in
                attempt.choice = choice
                attempt.checked = false
                persist(.draft)
            }
        }
        Button {
            if lesson.accepts(attempt) {
                persist(.resolve)
            } else {
                attempt.checked = true
                modelRequest += 1
                persist(.draft)
            }
        } label: {
            Text(english ? "Check" : "Comprobar").frame(maxWidth: .infinity)
        }
        .buttonStyle(LabButtonStyle(primary: true))
        .accessibilityIdentifier("lesson.check")
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { help }
            VStack(alignment: .leading, spacing: 8) { help }
        }
        .buttonStyle(LabButtonStyle())
    }

    @ViewBuilder private var help: some View {
        Button {
            attempt.hints = attempt.hints % 2 + 1
            persist(.draft)
        } label: {
            Label(english ? "Hint" : "Pista", systemImage: "lightbulb")
        }
        .accessibilityIdentifier("lesson.hint")
        Button(english ? "Explore again" : "Explorar de nuevo") {
            attempt.phase = .explore
            persist(.draft)
        }
        .accessibilityIdentifier("lesson.explore")
    }

    private func finding(_ evidence: LessonEvidence) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Label(english ? "Challenge solved" : "Reto resuelto", systemImage: "checkmark.circle")
                .font(Lab.font("control")).foregroundStyle(Lab.action)
            GuidePanel(title: words.title, text: words.finding, action: nil, english: english)
            if let key = evidence.prediction, let prediction = words.options[key] {
                HStack {
                    VStack {
                        Text(english ? "My prediction" : "Mi predicción").foregroundStyle(Lab.secondary)
                        Text(prediction)
                    }
                    Spacer()
                    Image(systemName: "arrow.right").foregroundStyle(Lab.action)
                    Spacer()
                    VStack {
                        Text(lesson == .rings ? (english ? "From below" : "Desde abajo") : (english ? "Sunlit at full Moon" : "Con luz en luna llena")).foregroundStyle(Lab.secondary)
                        Text(words.options[lesson == .rings ? "oval" : "half"]!)
                    }
                }
                .font(Lab.font("meta"))
                .padding(16)
                .background(Lab.surface, in: .rect(cornerRadius: 18))
            }
            Button {
                showing = true
            } label: {
                Label(english ? "Show someone" : "Enseñar a alguien", systemImage: "person.2")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(LabButtonStyle(primary: true))
            .accessibilityIdentifier("lesson.show")
            if let saved = progress.saved {
                if saved.id == evidence.id {
                    Button { confirmRemoval = true } label: {
                        Label(english ? "Saved" : "Guardado", systemImage: "bookmark.fill")
                    }
                    .accessibilityHint(english ? "Remove from saved findings" : "Quitar de mis hallazgos")
                    .accessibilityIdentifier("lesson.saved")
                } else {
                    Button(english ? "See original finding" : "Ver hallazgo original") { reviewing = true }
                        .accessibilityIdentifier("lesson.original")
                }
            } else {
                Button { persist(.save) } label: {
                    Label(english ? "Save finding" : "Guardar hallazgo", systemImage: "bookmark")
                }
                .accessibilityIdentifier("lesson.save")
            }
            Button {
                reviewing = false
                if attempt.phase == .finding {
                    attempt = LessonAttempt(lesson)
                    persist(.draft)
                }
            } label: {
                Label(attempt.phase == .finding ? (english ? "Try again" : "Volver a aprender") :
                        (english ? "Resume" : "Continuar"), systemImage: "arrow.counterclockwise")
            }
            .accessibilityIdentifier("lesson.replay")
        }
        .buttonStyle(LabButtonStyle())
    }

    private func move(_ value: Double) {
        guard !writing else { return }
        attempt.move(lesson, to: value)
        persist(.draft)
    }

    private func persist(_ operation: Operation) {
        guard !writing else { return }
        writing = true
        let draft = attempt
        Task {
            let committed = await players.writeLesson(lesson, owner: owner, attempt: draft, resolve: operation == .resolve,
                                                       save: operation == .save, remove: operation == .remove)
            writing = false
            failed = committed ? nil : operation
            guard committed else { return }
            if operation == .resolve { attempt.phase = .finding }
            if operation == .remove {
                reviewing = false
                if passport { dismiss() }
            }
        }
    }
}
