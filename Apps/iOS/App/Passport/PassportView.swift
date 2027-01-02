import SwiftUI

struct PassportEntry: Identifiable {
    enum Destination: Equatable {
        case orbit(OrbitaEntry.Action), arm, experiment
    }

    let id: String
    let title: String
    let glyph: String
    let destination: Destination?

    static func objects(for profile: ExplorerProfile?, english: Bool) -> [Self] {
        let info = Catalog.shared.content(english).info
        return (profile?.discoveries ?? []).map { id in
            let name = info[id]?.name
            return Self(
                id: "orbita.\(id)",
                title: name ?? (english ? "Archived discovery" : "Hallazgo archivado"),
                glyph: "globe.americas",
                destination: name.map { _ in .orbit(.object(id)) })
        }
        .sorted { ($0.title, $0.id) < ($1.title, $1.id) }
    }

    static func medals(for profile: ExplorerProfile?, english: Bool) -> [Self] {
        (profile?.medals ?? []).sorted().map { id in
            if id == "field" {
                return Self(
                    id: "medal.field",
                    title: english ? "Field explorer" : "Exploración espacial",
                    glyph: "medal.fill",
                    destination: .orbit(.quests))
            }
            let adventure = Adventure(rawValue: id)
            return Self(
                id: "medal.\(id)",
                title: adventure?.title(english) ?? (english ? "Archived medal" : "Medalla archivada"),
                glyph: "medal.fill",
                destination: adventure.map { .orbit(.adventure($0)) })
        }
    }

    static func quests(for profile: ExplorerProfile?, english: Bool) -> [Self] {
        let stars = profile?.stars ?? []
        return FieldQuest.allCases.filter { stars.contains($0.id) }.map { quest in
            Self(
                id: "quest.\(quest.rawValue)",
                title: quest.title(english),
                glyph: "star.fill",
                destination: .orbit(.quest(quest)))
        }
    }

    static func elbow(english: Bool) -> Self {
        Self(
            id: AnatomyChallenge.activityID,
            title: english ? "The moving elbow" : "El codo en movimiento",
            glyph: "hand.raised",
            destination: .arm)
    }

    static func gravity(english: Bool, discovered: Bool) -> Self {
        let words = Catalog.shared.experiment.words(english)
        return Self(
            id: discovered ? GravityExperimentContent.activityID : "experiment",
            title: discovered ? words.discovery : words.title,
            glyph: "moon",
            destination: .experiment)
    }
}

struct PassportView: View {
    let english: Bool
    let openOrbit: (OrbitaEntry.Action) -> Void
    let openArm: () -> Void

    @Environment(PlayerStore.self) private var players
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private enum Route { case experiment }
    @State private var selectedLesson: LessonID?

    private var accent: Color {
        colorScheme == .dark
            ? Color(red: 0.66, green: 0.89, blue: 0.83)
            : Color(red: 0.08, green: 0.34, blue: 0.29)
    }

    var body: some View {
        let profile = players.activeProfile
        let objects = PassportEntry.objects(for: profile, english: english)
        let medals = PassportEntry.medals(for: profile, english: english)
        let quests = PassportEntry.quests(for: profile, english: english)
        let elbowDiscovered = players.hasCompleted(AnatomyChallenge.activityID)
        let gravityDiscovered = players.hasCompleted(GravityExperimentContent.activityID)
        let saved = LessonID.allCases.filter { players.lesson($0).saved != nil }
        let count = objects.count + (elbowDiscovered ? 1 : 0) + (gravityDiscovered ? 1 : 0) + saved.count
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(profile?.displayName(english: english) ?? (english ? "Explorer" : "Explorador"))
                            .font(.title2.bold())
                            .accessibilityAddTraits(.isHeader)
                        Text(discoveryCount(count))
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("passport.count")
                        if count == 0 {
                            Text(english ? "Explore the rooms to add your first discovery." : "Explora las salas para añadir tu primer hallazgo.")
                        }
                    }
                    .padding(.vertical, 8)
                }
                if !saved.isEmpty {
                    Section(english ? "My findings" : "Mis hallazgos") {
                        ForEach(saved) { lesson in
                            Button { selectedLesson = lesson } label: {
                                Label(lesson.words(english).title, systemImage: "bookmark.fill")
                                    .frame(minHeight: 44)
                            }
                            .accessibilityIdentifier("passport.\(lesson.id)")
                        }
                    }
                }
                if !objects.isEmpty {
                    Section("Órbita") {
                        ForEach(objects) { row($0) }
                    }
                }
                if elbowDiscovered {
                    Section(english ? "Anatomy" : "Anatomía") {
                        row(.elbow(english: english))
                    }
                }
                if !medals.isEmpty {
                    Section(english ? "Órbita medals" : "Medallas de Órbita") {
                        ForEach(medals) { row($0) }
                    }
                }
                if !quests.isEmpty {
                    Section(english ? "Órbita quest stars" : "Estrellas de misiones de Órbita") {
                        ForEach(quests) { row($0) }
                    }
                }
                Section(english ? "What if…?" : "¿Y si…?") {
                    row(.gravity(english: english, discovered: gravityDiscovered))
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(english ? "Passport" : "Pasaporte")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(english ? "Done" : "Listo") { dismiss() }
                        .accessibilityIdentifier("passport.close")
                }
            }
            .navigationDestination(for: Route.self) { _ in
                GravityExperimentView(english: english)
            }
        }
        .tint(accent)
        .fullScreenCover(item: $selectedLesson) { lesson in
            LessonVisit(lesson: lesson, passport: true)
        }
    }

    @ViewBuilder private func row(_ entry: PassportEntry) -> some View {
        let label = Label(entry.title, systemImage: entry.glyph)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        switch entry.destination {
        case .experiment:
            NavigationLink(value: Route.experiment) { label }
                .accessibilityIdentifier("passport.\(entry.id)")
        case .orbit(let action):
            Button { openOrbit(action) } label: { label }
                .accessibilityIdentifier("passport.\(entry.id)")
        case .arm:
            Button(action: openArm) { label }
                .accessibilityIdentifier("passport.\(entry.id)")
        case nil:
            label
                .accessibilityHint(english ? "This exhibit can’t be opened from the passport." : "Esta exposición no se puede abrir desde el pasaporte.")
                .accessibilityIdentifier("passport.\(entry.id)")
        }
    }

    private func discoveryCount(_ count: Int) -> String {
        if count == 1 { return english ? "1 discovery" : "1 hallazgo" }
        return english ? "\(count) discoveries" : "\(count) hallazgos"
    }
}
