import Foundation

enum LessonPhase: String, Codable, Sendable, CaseIterable {
    case explore, challenge, finding
}

// The owning profile and the activity key provide the restoration route.
// The two positions use the model's own coordinates, never a screen location.
struct LessonAttempt: Codable, Equatable, Sendable {
    let id: UUID
    let activityID: String
    let version: Int
    var phase = LessonPhase.explore
    var exploration: Double
    var answer: Double
    var choice: String?
    var prediction: String?
    var observations: Set<String> = []
    var hints = 0
    var checked = false
    var startedChallenge = false
    var direction = 1

    init(_ lesson: LessonID) {
        id = UUID()
        activityID = lesson.rawValue
        version = lesson.version
        exploration = lesson.initial
        answer = lesson.start
    }
}

struct LessonEvidence: Codable, Equatable, Sendable, Identifiable {
    let id: UUID
    let activityID: String
    let version: Int
    let date: Date
    let reference: Double
    let result: Double
    let prediction: String?
    let choice: String?

    init(_ lesson: LessonID, attempt: LessonAttempt) {
        id = attempt.id
        activityID = lesson.rawValue
        version = attempt.version
        date = Date()
        reference = lesson.reference
        result = attempt.answer
        prediction = attempt.prediction
        choice = attempt.choice
    }
}

struct LessonProgress: Codable, Equatable, Sendable {
    var attempt: LessonAttempt?
    var resolution: LessonEvidence?
    var saved: LessonEvidence?

    // Saving a finding from the passport must not replace a later draft.
    mutating func record(
        _ lesson: LessonID, attempt next: LessonAttempt, resolve: Bool, save: Bool, remove: Bool
    ) -> Bool {
        guard next.activityID == lesson.rawValue, next.version == lesson.version,
              lesson.valid(next.exploration), lesson.valid(next.answer) else { return false }
        switch (resolve, save, remove) {
        case (false, false, false):
            // A delayed autosave cannot move a completed attempt back into its challenge.
            if resolution?.id == next.id { return true }
            guard next.phase != .finding else { return false }
            attempt = next
        case (true, false, false):
            if resolution?.id == next.id { return true }
            guard lesson.accepts(next) else { return false }
            attempt = next
            attempt?.phase = .finding
            resolution = LessonEvidence(lesson, attempt: next)
        case (false, true, false):
            guard let resolution else { return false }
            if saved == nil { saved = resolution }
        case (false, false, true):
            saved = nil
        default:
            return false
        }
        return true
    }
}
