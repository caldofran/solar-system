import Foundation

struct FactCard: Codable, Sendable {
    let name, type, color, intro, fact, diameter, period: String
}

struct Question: Codable, Sendable {
    let topic: String?
    let options: [String]
    let answer, question, hint, explanation: String
}

struct SpaceEvent: Codable, Sendable, Identifiable {
    let name, description: String
    let kind: String?
    let diagram, diagramText: String?
    let time: Double
    var date: Date { Date(timeIntervalSince1970: time / 1000) }
    var id: Double { time }
}

struct Education: Codable, Sendable {
    let info: [String: FactCard]
    let missions: [Question]
    let events, milestones: [SpaceEvent]
}

struct Catalog: Decodable, Sendable {
    let es, en: Education
    let anatomy: AnatomyContent
    let experiment: GravityExperimentContent
    let lessons: [LessonContent]
    func content(_ english: Bool) -> Education { english ? en : es }

    static let shared: Catalog = {
        guard let url = Bundle.main.url(forResource: "catalog", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let catalog = try? JSONDecoder().decode(Catalog.self, from: data)
        else {
            preconditionFailure("Missing or invalid catalog.json. Run npm run native:prepare before building.")
        }
        return catalog
    }()
}
