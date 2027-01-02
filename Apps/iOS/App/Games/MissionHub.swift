import SwiftUI

struct MissionHub: View {
    enum Entry: Hashable {
        case overview
        case adventure(Adventure)
        case quests
        case quest(FieldQuest)
    }

    let onExplore: () -> Void
    @Environment(PlayerStore.self) private var players
    @Environment(\.dismiss) private var dismiss
    @AppStorage("english") private var languagePreference = false
    @State private var english: Bool
    @State private var page: Entry

    init(english: Bool, entry: Entry = .overview, onExplore: @escaping () -> Void) {
        _english = State(initialValue: english)
        _page = State(initialValue: entry)
        self.onExplore = onExplore
    }

    var body: some View {
        VStack(spacing: 0) {
            GameHeader(title: english ? "Missions" : "Misiones", english: english,
                       back: page == .overview ? nil : { page = .overview },
                       switchLanguage: switchLanguage, dismiss: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    switch page {
                    case .overview:
                        missionBoard
                    case .adventure(let adventure):
                        QuizBoard(adventure: adventure, english: english, onExplore: onExplore, onBack: { page = .overview })
                    case .quests:
                        questsBoard
                    case .quest(let quest):
                        QuestBoard(quest: quest, english: english, onExplore: onExplore)
                    }
                }
                .frame(maxWidth: page == .overview || page == .quests ? 860 : 630)
                .padding(18)
                .frame(maxWidth: .infinity)
            }
            .id(page)
        }
        .background { GameBackdrop() }
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
        .onAppear {
            if players.takeISSQuizRequest(), page == .overview { page = .adventure(.ISS) }
        }
        .onChange(of: languagePreference) { _, value in english = value }
    }

    private func switchLanguage() {
        english.toggle()
        languagePreference = english
    }

    private var missionBoard: some View {
        VStack(alignment: .leading, spacing: 22) {
            console
            VStack(alignment: .leading, spacing: 12) {
                GameHeading(title: english ? "Experiments" : "Experimentos")
                LessonHub(english: english)
            }
            VStack(alignment: .leading, spacing: 12) {
                GameHeading(title: english ? "Quiz adventures" : "Aventuras de preguntas")
                LazyVGrid(columns: GameTheme.columns(220), spacing: 12) {
                    ForEach(Adventure.allCases) { adventure in
                        adventureCard(adventure)
                    }
                }
            }
            questsBoard
        }
    }

    private var questsBoard: some View {
        VStack(alignment: .leading, spacing: 12) {
            GameHeading(title: english ? "Exploration quests" : "Misiones de exploración")
            LazyVGrid(columns: GameTheme.columns(220), spacing: 12) {
                ForEach(FieldQuest.allCases) { quest in
                    questCard(quest)
                }
            }
        }
    }

    private var console: some View {
        let profile = players.activeProfile
        let name = profile?.displayName(english: english) ?? (english ? "Explorer" : "Explorador")
        let level = profile?.level ?? 1
        let stars = profile?.stars.count ?? 0
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text(players.avatar)
                    .font(.largeTitle)
                    .frame(width: 56, height: 56)
                    .background(GameTheme.cyan.opacity(0.13), in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    GameHeading(title: name)
                    Text(english ? "Level \(level)" : "Nivel \(level)")
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(GameTheme.cyan)
                }
                Spacer(minLength: 0)
                Label {
                    Text(stars, format: .number)
                } icon: {
                    Image(systemName: "star.fill")
                        .foregroundStyle(GameTheme.gold)
                }
                .font(.system(.title3, design: .rounded, weight: .heavy))
                .accessibilityLabel(english ? "\(stars) stars" : "\(stars) estrellas")
            }
            GameProgress(count: profile?.levelSteps ?? 0, total: 5, tint: GameTheme.cyan,
                         label: english ? "Progress to the next level" : "Progreso hacia el siguiente nivel")
            if players.localSaveFailed {
                Label(english ? "This device could not save your progress." : "Este dispositivo no pudo guardar tu progreso.",
                      systemImage: "exclamationmark.triangle")
                    .foregroundStyle(GameTheme.coral)
            }
        }
        .padding(16)
        .modifier(GamePanel(tint: GameTheme.cyan))
    }

    private func adventureCard(_ adventure: Adventure) -> some View {
        let questions = adventure.questions(in: Catalog.shared.content(english))
        let count = questions.filter { players.quiz(adventure.id).correct.contains($0.starID) }.count
        let medal = players.activeProfile?.medals.contains(adventure.id) ?? false
        let progress = english ? "\(count) of \(questions.count) stars" : "\(count) de \(questions.count) estrellas"
        return missionCard(title: adventure.title(english), subtitle: progress, glyph: adventure.glyph,
                           tint: adventure.tint, award: medal ? "medal.fill" : nil,
                           awardLabel: english ? "Medal earned" : "Medalla ganada") {
            AppFeedback.tap()
            page = .adventure(adventure)
        }
    }

    private func questCard(_ quest: FieldQuest) -> some View {
        let earned = players.activeProfile?.stars.contains(quest.id) ?? false
        let subtitle = earned ? (english ? "Star earned" : "Estrella ganada") : nil
        return missionCard(title: quest.title(english), subtitle: subtitle, glyph: quest.glyph,
                           tint: quest.tint, award: earned ? "star.fill" : nil) {
            AppFeedback.tap()
            page = .quest(quest)
        }
    }

    private func missionCard(title: String, subtitle: String?, glyph: String, tint: Color,
                             award: String?, awardLabel: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                GameGlyph(systemName: glyph, tint: tint)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(.body, design: .rounded, weight: .heavy))
                        .foregroundStyle(.white)
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundStyle(GameTheme.soft)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: award ?? "chevron.right")
                    .foregroundStyle(award == nil ? GameTheme.soft : GameTheme.gold)
                    .accessibilityLabel(awardLabel ?? "")
                    .accessibilityHidden(award == nil || awardLabel == nil)
            }
            .padding(12)
            .frame(minHeight: 76)
            .contentShape(Rectangle())
            .modifier(GamePanel(tint: tint))
        }
        .buttonStyle(GamePressStyle())
    }
}

private struct QuizBoard: View {
    let adventure: Adventure
    let english: Bool
    let onExplore: () -> Void
    let onBack: () -> Void

    @Environment(PlayerStore.self) private var players

    var body: some View {
        let catalog = Catalog.shared.content(english)
        let questions = adventure.questions(in: catalog)
        let run = players.quiz(adventure.id)
        let earned = questions.filter { run.correct.contains($0.starID) }.count
        VStack(alignment: .leading, spacing: 16) {
            GameHeading(title: adventure.title(english), tint: adventure.tint)
            if let index = questions.firstIndex(where: { !run.reviewed.contains($0.starID) }) {
                GameProgress(count: earned, total: questions.count, tint: adventure.tint,
                             label: english ? "Quiz stars" : "Estrellas de la aventura")
                quizQuestion(questions[index], index: index, questions: questions, run: run, catalog: catalog)
            } else if !questions.isEmpty {
                celebration(count: questions.count)
            }
        }
    }

    private func quizQuestion(_ question: Question, index: Int, questions: [Question], run: QuizRun,
                              catalog: Education) -> some View {
        let correct = run.correct.contains(question.starID)
        let misses = run.misses[question.starID] ?? []
        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Text(english ? "Question \(index + 1) of \(questions.count)" : "Pregunta \(index + 1) de \(questions.count)")
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(adventure.tint)
                GameHeading(title: question.question)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .modifier(GamePanel(tint: adventure.tint))
            ForEach(question.options, id: \.self) { option in
                let choiceCorrect = correct && option == question.answer
                let choiceWrong = misses.contains(option)
                Button {
                    let won = option == question.answer
                    players.answer(pack: adventure.id, question: question.starID, choice: option, correct: won)
                    if won {
                        AppFeedback.success()
                    } else {
                        AppFeedback.tap()
                    }
                    AccessibilityNotification.Announcement(won ? question.explanation : question.hint).post()
                } label: {
                    answerRow(option, name: catalog.info[option]?.name ?? option, correct: choiceCorrect, wrong: choiceWrong)
                }
                .buttonStyle(GamePressStyle())
                .accessibilityIdentifier("answer." + option)
                .disabled(correct || choiceWrong)
                .accessibilityValue(choiceCorrect ? (english ? "Correct" : "Correcta")
                                    : choiceWrong ? (english ? "Try another answer" : "Prueba otra respuesta") : "")
            }
            if correct {
                feedback(english ? "Correct!" : "¡Acertaste!", question.explanation, "star.fill", GameTheme.gold)
                let last = index == questions.count - 1
                Button {
                    players.review(pack: adventure.id, question: question.starID,
                                   allQuestions: Set(questions.map(\.starID)))
                    if last { AppFeedback.success() }
                } label: {
                    Label(last ? (english ? "See medal" : "Ver medalla") : (english ? "Next question" : "Siguiente pregunta"),
                          systemImage: last ? "medal.fill" : "arrow.right")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(GameActionStyle(tint: adventure.tint, prominent: true))
            } else if !misses.isEmpty {
                feedback(english ? "Try again" : "Prueba otra vez", question.hint, "lightbulb.fill", GameTheme.violet)
            }
            if !correct {
                Button(action: onExplore) {
                    Label(english ? "Explore the map" : "Explorar el mapa", systemImage: "globe.americas")
                }
                .buttonStyle(GameActionStyle())
            }
        }
        .id(question.starID)
    }

    private func answerRow(_ id: String, name: String, correct: Bool, wrong: Bool) -> some View {
        HStack(spacing: 12) {
            GamePlanet(id: id, size: 38)
            Text(name)
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(wrong ? GameTheme.soft : .white)
            Spacer(minLength: 5)
            if correct || wrong {
                Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle")
                    .foregroundStyle(correct ? GameTheme.green : GameTheme.coral)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .frame(minHeight: 54)
        .contentShape(Rectangle())
        .modifier(GamePanel(tint: correct ? GameTheme.green : GameTheme.violet))
    }

    private func feedback(_ label: String, _ detail: String, _ glyph: String, _ tint: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            GameGlyph(systemName: glyph, tint: tint)
            VStack(alignment: .leading, spacing: 5) {
                Text(label)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(tint)
                Text(detail)
                    .foregroundStyle(.white)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(GamePanel(tint: tint))
        .accessibilityElement(children: .combine)
    }

    private func celebration(count: Int) -> some View {
        VStack(spacing: 15) {
            Image(systemName: "medal.fill")
                .font(.system(size: 66, weight: .medium))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(GameTheme.gold)
                .padding(16)
                .background(GameTheme.gold.opacity(0.12), in: Circle())
                .accessibilityHidden(true)
            GameHeading(title: english ? "Mission complete!" : "¡Misión cumplida!")
            Text(english ? "You earned all \(count) stars and a medal." : "Has ganado las \(count) estrellas y una medalla.")
                .multilineTextAlignment(.center)
                .foregroundStyle(GameTheme.soft)
            Button {
                players.replay(adventure.id)
                AppFeedback.tap()
            } label: {
                Label(english ? "Play again" : "Volver a jugar", systemImage: "arrow.counterclockwise")
            }
            .buttonStyle(GameActionStyle(tint: GameTheme.gold, prominent: true))
            Button(english ? "All missions" : "Todas las misiones", action: onBack)
                .buttonStyle(GameActionStyle())
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .modifier(GamePanel(tint: GameTheme.gold))
    }
}
