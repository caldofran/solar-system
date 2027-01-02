import Foundation
import Testing
import SwiftData
@testable import Whymu

@MainActor
private final class LessonCloud: ExplorerCloudStore {
    var dictionaryRepresentation: [String: Any] = [:]
    func synchronize() -> Bool { true }
    func data(forKey key: String) -> Data? { dictionaryRepresentation[key] as? Data }
    func set(_ value: Any?, forKey key: String) { dictionaryRepresentation[key] = value }
}

@MainActor
struct LessonProgressTests {
    @Test func anUnreadableActiveProfileDoesNotExposeTheNextExplorersFindings() async throws {
        let suite = "LessonProgressTests." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(suite)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer {
            defaults.removePersistentDomain(forName: suite)
            try? FileManager.default.removeItem(at: directory)
        }
        let url = directory.appendingPathComponent("OrbitaExplorers.store")
        let missing = UUID()
        var sibling = ExplorerProfile()
        var completed = LessonAttempt(.moon)
        completed.answer = 1
        sibling.lessons = [LessonID.moon.id: LessonProgress(saved: LessonEvidence(.moon, attempt: completed))]
        do {
            let schema = Schema([LocalExplorer.self])
            let config = ModelConfiguration("OrbitaExplorers", schema: schema, url: url, cloudKitDatabase: .none)
            let store = try ModelContainer(for: schema, configurations: [config])
            store.mainContext.insert(LocalExplorer(id: missing, payload: Data()))
            store.mainContext.insert(LocalExplorer(id: sibling.id, payload: try JSONEncoder().encode(sibling)))
            try store.mainContext.save()
        }
        defaults.set(missing.uuidString, forKey: "orbita.activeExplorer")
        let players = PlayerStore(storeURL: url, defaults: defaults)
        players.discover("ISS")
        await players.load()
        #expect(players.activeProfile == nil && players.ensureLessonOwner() == nil)
        #expect(players.lesson(.moon).saved == nil)
        players.select(sibling.id)
        #expect(players.lesson(.moon).saved?.id == completed.id)
        #expect(players.activeProfile?.discoveries.isEmpty == true)
    }

    @Test func aDraftBelongsToItsOwnerEvenWhenAnotherExplorerIsActive() async throws {
        let suite = "LessonProgressTests." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(suite)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer {
            defaults.removePersistentDomain(forName: suite)
            try? FileManager.default.removeItem(at: directory)
        }
        let url = directory.appendingPathComponent("OrbitaExplorers.store")
        let players = PlayerStore(storeURL: url, defaults: defaults)
        #expect(players.ensureLessonOwner() == nil)
        await players.load()
        let owner = try #require(players.ensureLessonOwner())
        players.discover("Saturn")
        players.saveProfile(id: nil, name: "Test", avatar: "🌙")
        let second = try #require(players.activeID)
        #expect(second != owner)

        var draft = LessonAttempt(.home)
        draft.phase = .challenge
        draft.exploration = 2
        draft.answer = 1
        draft.choice = "night"
        draft.hints = 1
        draft.startedChallenge = true
        draft.checked = true
        draft.direction = -1
        draft.observations.insert("night")
        #expect(await players.writeLesson(.home, owner: owner, attempt: draft))
        #expect(players.lesson(.home) == LessonProgress())
        #expect(!players.hasCompleted(LessonID.home.rawValue))
        players.saveArmAngle(75)
        await players.waitForPendingSaves()

        let reopened = PlayerStore(storeURL: url, defaults: defaults)
        await reopened.load()
        #expect(reopened.activeID == second)
        #expect(reopened.armAngle == 75)
        #expect(reopened.lesson(.home) == LessonProgress())
        reopened.select(owner)
        #expect(reopened.lesson(.home).attempt == draft)
        #expect(reopened.lesson(.home).resolution == nil)
        #expect(reopened.activeProfile?.discoveries == ["Saturn"])
        #expect(reopened.armAngle == 0)
    }

    @Test func completionSavingAndReplayingAreSeparateTransactions() async throws {
        let suite = "LessonProgressTests." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let players = PlayerStore(inMemory: true, defaults: defaults)
        await players.load()
        let owner = try #require(players.ensureLessonOwner())
        let lesson = LessonID.home
        var attempt = LessonAttempt(lesson)
        attempt.phase = .challenge
        attempt.answer = 0
        attempt.choice = "day"
        #expect(await players.writeLesson(lesson, owner: owner, attempt: attempt, save: true) == false)
        #expect(await players.writeLesson(lesson, owner: owner, attempt: attempt, resolve: true))
        let original = try #require(players.lesson(lesson).resolution)
        #expect(original.choice == "day")
        #expect(players.lesson(lesson).attempt?.phase == .finding)
        #expect(players.lesson(lesson).saved == nil)
        #expect(players.hasCompleted(lesson.rawValue))
        #expect(await players.writeLesson(lesson, owner: owner, attempt: attempt, resolve: true))
        #expect(players.lesson(lesson).resolution == original)
        for _ in 0..<2 {
            #expect(await players.writeLesson(lesson, owner: owner, attempt: attempt, save: true))
            #expect(players.lesson(lesson).saved == original)
        }

        var replay = LessonAttempt(lesson)
        #expect(await players.writeLesson(lesson, owner: owner, attempt: replay))
        #expect(players.lesson(lesson).resolution == original)
        replay.answer = 0
        replay.choice = "day"
        #expect(await players.writeLesson(lesson, owner: owner, attempt: replay, resolve: true))
        #expect(players.lesson(lesson).resolution?.id == replay.id)
        #expect(await players.writeLesson(lesson, owner: owner, attempt: replay, save: true))
        #expect(players.lesson(lesson).saved == original)
        #expect(await players.writeLesson(lesson, owner: owner, attempt: attempt, remove: true))
        #expect(players.lesson(lesson).saved == nil)
        #expect(players.lesson(lesson).attempt?.id == replay.id)
        #expect(players.lesson(lesson).resolution?.id == replay.id)
        #expect(players.activeProfile?.museum?.activities == [lesson.rawValue])
        #expect(players.activeProfile?.stars.isEmpty == true)
        #expect(players.activeProfile?.levelSteps == 0)
    }

    @Test func invalidWritesCannotReplaceADraftOrClaimSuccess() async throws {
        let suite = "LessonProgressTests." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let players = PlayerStore(inMemory: true, defaults: defaults)
        await players.load()
        let owner = try #require(players.ensureLessonOwner())
        for lesson in LessonID.allCases {
            let draft = LessonAttempt(lesson)
            #expect(await players.writeLesson(lesson, owner: owner, attempt: draft))
            #expect(await players.writeLesson(lesson, owner: owner, attempt: draft, resolve: true) == false)
            #expect(await players.writeLesson(lesson, owner: UUID(), attempt: draft, resolve: true) == false)
            var invalid = draft
            invalid.answer = .infinity
            #expect(await players.writeLesson(lesson, owner: owner, attempt: invalid, resolve: true) == false)
            #expect(players.lesson(lesson).attempt == draft)
            #expect(!players.hasCompleted(lesson.rawValue))
        }
        let profile = try #require(players.activeProfile)
        #expect(try JSONDecoder().decode(ExplorerProfile.self, from: JSONEncoder().encode(profile)) == profile)
    }

    @Test func syncSharesOnlyTheCreditAndPreservesLocalEvidenceDuringMerge() async throws {
        let suite = "LessonProgressTests." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let cloud = LessonCloud()
        let players = PlayerStore(
            inMemory: true, defaults: defaults, makeCloud: { cloud },
            currentCloudAccount: { "Test account" as NSString })
        await players.load()
        let owner = try #require(players.ensureLessonOwner())
        players.setSyncEnabled(true)
        var attempt = LessonAttempt(.home)
        attempt.answer = 0
        attempt.choice = "day"
        #expect(await players.writeLesson(.home, owner: owner, attempt: attempt, resolve: true))
        #expect(await players.writeLesson(.home, owner: owner, attempt: attempt, save: true))
        players.discover("Earth")
        let key = "orbita.explorer.v1." + owner.uuidString
        let data = try #require(cloud.data(forKey: key))
        var remote = try JSONDecoder().decode(ExplorerProfile.self, from: data)
        #expect(remote.museum?.activities == [LessonID.home.rawValue])
        #expect(remote.lessons == nil)

        players.setSyncEnabled(false)
        remote.discoveries.insert("Moon")
        cloud.set(try JSONEncoder().encode(remote), forKey: key)
        players.setSyncEnabled(true)
        #expect(players.activeProfile?.discoveries == ["Earth", "Moon"])
        #expect(players.lesson(.home).saved?.id == attempt.id)
        await players.waitForPendingSaves()
    }
}
