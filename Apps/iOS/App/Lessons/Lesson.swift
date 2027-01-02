import Foundation

struct LessonContent: Decodable, Sendable {
    let id: String
    let version: Int
    let es, en: Script

    struct Script: Decodable, Sendable {
        let title, question, action, caption, challenge, finding, show: String
        let prediction: String?
        let observations, feedback, options: [String: String]
        let hints, stops: [String]
    }
}

enum LessonID: String, CaseIterable, Identifiable, Sendable {
    case home = "solar.light.home"
    case moon = "solar.moon.views"
    case rings = "solar.rings.view"

    var id: String { rawValue }
    var content: LessonContent {
        // Each bundled model has exactly one bilingual script, checked in tests.
        Catalog.shared.lessons.first { $0.id == rawValue }!
    }

    var version: Int { content.version }
    func words(_ english: Bool) -> LessonContent.Script { english ? content.en : content.es }

    var bodyID: String {
        switch self {
        case .home: "Earth"
        case .moon: "Moon"
        case .rings: "Saturn"
        }
    }

    var initial: Double {
        switch self {
        case .home: 0
        case .moon: 1
        case .rings: 0
        }
    }

    var start: Double {
        switch self {
        case .home: 3
        case .moon: 2
        case .rings: 50
        }
    }

    var reference: Double {
        switch self {
        case .home: 2
        case .moon: 2
        case .rings: 50
        }
    }

    func accepts(_ attempt: LessonAttempt) -> Bool {
        switch self {
        case .home: HomeModel.accepts(attempt.answer, choice: attempt.choice)
        case .moon: MoonModel.accepts(attempt.answer)
        case .rings: RingsModel.accepts(attempt.answer)
        }
    }

    func feedback(_ attempt: LessonAttempt) -> String {
        switch self {
        case .home:
            if attempt.choice == nil { return "choose" }
            return attempt.answer == 0 ? "sky" : "turn"
        case .moon: return observation(attempt.answer)
        case .rings: return attempt.answer < 50 ? "above" : attempt.answer == 50 ? "edge" : "more"
        }
    }

    func observation(_ position: Double) -> String {
        switch self {
        case .home: ["noon", "sunset", "midnight", "sunrise"][Int(HomeModel.wrapped(position))]
        case .moon: ["new", "first", "full", "last"][Int(MoonModel.wrapped(position))]
        case .rings: RingsModel.observation(position)
        }
    }

    func valid(_ position: Double) -> Bool {
        switch self {
        case .home, .moon: (0...3).contains(position) && position.rounded() == position
        case .rings: (0...100).contains(position)
        }
    }

    func label(_ value: Double, english: Bool) -> String {
        guard valid(value) else { return words(english).title }
        if self == .rings { return RingsModel.positionName(value, english: english) }
        let stop = words(english).stops[Int(value)]
        return self == .home ? (english ? "House · " : "Casa · ") + stop : stop
    }

    func observed(_ attempt: LessonAttempt) -> Bool {
        switch self {
        case .home: attempt.observations.contains("midnight")
        case .moon: attempt.observations.contains("full")
        case .rings: attempt.observations.isSuperset(of: ["edge", "below"])
        }
    }
}

extension LessonAttempt {
    var position: Double { phase == .explore ? exploration : answer }
    var covered: Bool { phase == .challenge && !checked && activityID != LessonID.rings.id }
    var firstCrossing: Bool { phase == .explore && !observations.contains("edge") }

    mutating func move(_ lesson: LessonID, to value: Double) {
        if lesson == .moon {
            let delta = MoonModel.delta(from: position, to: value, direction: direction)
            if delta != 0 { direction = delta > 0 ? 1 : -1 }
        }
        if phase == .explore {
            exploration = value
            observations.insert(lesson.observation(value))
        } else if phase == .challenge {
            answer = value
            checked = false
        }
    }

    mutating func reset(_ lesson: LessonID) {
        if phase == .explore {
            exploration = lesson.initial
            observations.removeAll()
            prediction = nil
        } else {
            answer = lesson.start
            choice = nil
            checked = false
        }
    }
}
