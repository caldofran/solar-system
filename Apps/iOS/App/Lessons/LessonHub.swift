import SwiftUI

struct LessonHub: View {
    let english: Bool
    @Environment(PlayerStore.self) private var players
    @State private var selected: LessonID?
    @AccessibilityFocusState private var focus: LessonID?
    @State private var origin: LessonID?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(LessonID.allCases) { lesson in
                Button {
                    origin = lesson
                    selected = lesson
                } label: {
                    HStack(spacing: 14) {
                        GamePlanet(id: lesson.bodyID, size: 50)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(lesson.words(english).title).font(Lab.font("card"))
                            Text(status(lesson)).foregroundStyle(Lab.secondary).font(Lab.font("meta"))
                        }
                        Spacer()
                        Image(systemName: players.hasCompleted(lesson.id) ? "checkmark.circle" : "chevron.right")
                            .foregroundStyle(Lab.action)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("open.\(lesson.id)")
                .accessibilityFocused($focus, equals: lesson)
                if lesson != LessonID.allCases.last { Divider().overlay(Lab.decorativeRule) }
            }
        }
        .background(Lab.surface, in: RoundedRectangle(cornerRadius: 26))
        .fullScreenCover(item: $selected, onDismiss: { focus = origin }) { lesson in
            LessonVisit(lesson: lesson)
        }
    }

    private func status(_ lesson: LessonID) -> String {
        switch players.lesson(lesson).attempt?.phase {
        case .explore: english ? "Keep exploring" : "Seguir explorando"
        case .challenge: english ? "Resume challenge" : "Retomar el reto"
        case .finding: english ? "See finding" : "Ver hallazgo"
        case nil: english ? "Try the model" : "Experimentar"
        }
    }
}

struct LessonVisit: View {
    let lesson: LessonID
    var passport = false
    @Environment(PlayerStore.self) private var players
    @Environment(\.dismiss) private var dismiss
    @AppStorage("english") private var english = false
    @State private var owner: UUID?

    var body: some View {
        Group {
            if let owner, players.activeID == owner {
                LessonScreen(lesson: lesson, owner: owner, progress: players.lesson(lesson), passport: passport)
            } else {
                ContentUnavailableView {
                    Label(english ? "Explorer unavailable" : "Explorador no disponible", systemImage: "person.crop.circle")
                } actions: {
                    Button(english ? "Back" : "Volver") { dismiss() }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Lab.canvas.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onAppear { owner = players.ensureLessonOwner() }
        .onChange(of: players.activeID) { _, active in
            if let owner, active != owner { dismiss() }
        }
    }
}
