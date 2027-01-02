import Foundation
import Observation
import SwiftData
import UIKit

@Model
final class LocalExplorer {
    @Attribute(.unique) var id: UUID
    var payload: Data

    init(id: UUID, payload: Data) {
        self.id = id
        self.payload = payload
    }
}

struct QuizRun: Codable, Equatable, Sendable {
    var round = 0
    var correct: Set<String> = []
    var reviewed: Set<String> = []
    var misses: [String: Set<String>] = [:]

    func merged(with other: Self) -> Self {
        guard round == other.round else { return round > other.round ? self : other }
        var result = self
        result.correct.formUnion(other.correct)
        result.reviewed.formUnion(other.reviewed)
        for (question, options) in other.misses {
            result.misses[question, default: []].formUnion(options)
        }
        return result
    }
}

enum LearningDepth: String, Codable, CaseIterable, Sendable {
    case discover, explore, investigate
}

struct ExplorerPreference<Value: Comparable & Codable & Sendable>: Codable, Equatable, Sendable {
    var value: Value
    var edited = Date()

    func merged(with other: Self) -> Self {
        if edited != other.edited { return edited > other.edited ? self : other }
        return value <= other.value ? self : other
    }
}

struct MuseumProgress: Codable, Equatable, Sendable {
    // Keep the raw value so a newer learning depth can sync through this version.
    var roomDepths: [String: ExplorerPreference<String>]?
    var armAngle: ExplorerPreference<Double>?
    var activities: Set<String>?

    func merged(with other: Self) -> Self {
        var result = self
        if let roomDepths = other.roomDepths {
            result.roomDepths = (result.roomDepths ?? [:]).merging(roomDepths) { $0.merged(with: $1) }
        }
        if let armAngle = other.armAngle {
            result.armAngle = result.armAngle?.merged(with: armAngle) ?? armAngle
        }
        if let activities = other.activities {
            result.activities = (result.activities ?? []).union(activities)
        }
        return result
    }
}

struct ExplorerProfile: Codable, Equatable, Identifiable, Sendable {
    var id = UUID()
    var created = Date()
    var name = ""
    var avatar = "🧑‍🚀"
    var identityEdited = Date.distantPast
    var discoveries: Set<String> = []
    var events: Set<String> = []
    var stars: Set<String> = []
    var medals: Set<String> = []
    var quizzes: [String: QuizRun] = [:]
    var museum: MuseumProgress?
    // Attempts and private comparisons stay in this device's SwiftData payload.
    var lessons: [String: LessonProgress]?

    var cloudProfile: Self {
        var copy = self
        copy.lessons = nil
        return copy
    }

    var level: Int { 1 + (discoveries.count + stars.count) / 5 }
    var levelSteps: Int { (discoveries.count + stars.count) % 5 }

    func displayName(english: Bool) -> String {
        name.isEmpty ? (english ? "Explorer" : "Explorador") : name
    }

    func merged(with other: Self) -> Self {
        var result = self
        if other.identityEdited > identityEdited
            || (other.identityEdited == identityEdited && [other.name, other.avatar].lexicographicallyPrecedes([name, avatar])) {
            result.name = other.name
            result.avatar = other.avatar
            result.identityEdited = other.identityEdited
        }
        result.created = min(created, other.created)
        result.discoveries.formUnion(other.discoveries)
        result.events.formUnion(other.events)
        result.stars.formUnion(other.stars)
        result.medals.formUnion(other.medals)
        for (pack, run) in other.quizzes {
            result.quizzes[pack] = result.quizzes[pack, default: QuizRun()].merged(with: run)
        }
        if let museum = other.museum {
            result.museum = result.museum?.merged(with: museum) ?? museum
        }
        return result
    }
}

@ModelActor
private actor ExplorerPersistence {
    private var rows: [UUID: LocalExplorer] = [:]

    static func open(inMemory: Bool, storeURL: URL?) throws -> ExplorerPersistence {
        let schema = Schema([LocalExplorer.self])
        let configuration: ModelConfiguration
        if let storeURL, !inMemory {
            configuration = ModelConfiguration("OrbitaExplorers", schema: schema, url: storeURL, cloudKitDatabase: .none)
        } else {
            configuration = ModelConfiguration(
                "OrbitaExplorers", schema: schema, isStoredInMemoryOnly: inMemory, cloudKitDatabase: .none
            )
        }
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return ExplorerPersistence(modelContainer: container)
    }

    func loadProfiles() throws -> (profiles: [ExplorerProfile], hasUnreadableRows: Bool) {
        modelContext.autosaveEnabled = false
        var profiles: [ExplorerProfile] = []
        var hasUnreadableRows = false
        for row in try modelContext.fetch(FetchDescriptor<LocalExplorer>()) {
            rows[row.id] = row
            guard let profile = try? JSONDecoder().decode(ExplorerProfile.self, from: row.payload),
                  profile.id == row.id else {
                hasUnreadableRows = true
                continue
            }
            profiles.append(profile)
        }
        return (profiles, hasUnreadableRows)
    }

    func save(_ profile: ExplorerProfile) throws {
        let payload = try JSONEncoder().encode(profile)
        let isNew = rows[profile.id] == nil
        if let row = rows[profile.id] {
            row.payload = payload
        } else {
            let row = LocalExplorer(id: profile.id, payload: payload)
            modelContext.insert(row)
            rows[profile.id] = row
        }
        do {
            try modelContext.save()
        } catch {
            // A later save for a different explorer must not commit this failed edit.
            modelContext.rollback()
            if isNew { rows.removeValue(forKey: profile.id) }
            throw error
        }
    }
}

private final class PlayerNotifications {
    private var tokens: [NSObjectProtocol] = []

    init(tokens: [NSObjectProtocol]) {
        self.tokens = tokens
    }

    deinit {
        for token in tokens { NotificationCenter.default.removeObserver(token) }
    }
}

@MainActor
protocol ExplorerCloudStore: AnyObject {
    var dictionaryRepresentation: [String: Any] { get }
    func synchronize() -> Bool
    func data(forKey key: String) -> Data?
    func set(_ value: Any?, forKey key: String)
}

extension NSUbiquitousKeyValueStore: ExplorerCloudStore {}

@Observable
@MainActor
final class PlayerStore {
    enum CloudStatus {
        case off, active, unavailable, pending, quotaReached, accountChanged
    }

    private static let profilePrefix = "orbita.explorer.v1."
    private static let activeKey = "orbita.activeExplorer"
    private static let syncKey = "orbita.explorerCloudSync"
    private static let syncAccountKey = "orbita.explorerCloudAccount"
    private static let destinations: Set<String> = [
        "Sun", "Mercury", "Venus", "Earth", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune",
        "Pluto", "Moon", "Io", "Europa", "Ganymede", "Callisto", "Belt", "ISS",
    ]

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let makeCloud: (() -> any ExplorerCloudStore)?
    @ObservationIgnored private let currentCloudAccount: () -> NSObject?
    @ObservationIgnored private let inMemory: Bool
    @ObservationIgnored private let storeURL: URL?
    @ObservationIgnored private var persistence: ExplorerPersistence?
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    @ObservationIgnored private var saveTask: Task<Bool, Never>?
    @ObservationIgnored private var pendingWrites = 0
    @ObservationIgnored private var backgroundSave = UIBackgroundTaskIdentifier.invalid
    @ObservationIgnored private var pendingDiscoveries: Set<String> = []
    @ObservationIgnored private var authorizedAccount: NSObject?
    @ObservationIgnored private var cloud: (any ExplorerCloudStore)?
    @ObservationIgnored private var notifications: PlayerNotifications?
    @ObservationIgnored private var syncRetry: Task<Void, Never>?
    @ObservationIgnored private var cloudSession: UUID?
    @ObservationIgnored private var pendingISSQuiz = false

    private(set) var profiles: [ExplorerProfile] = []
    private(set) var activeID: UUID?
    private(set) var isLoading = true
    private(set) var syncEnabled = false
    private(set) var localSaveFailed = false
    private var unreadableSelection: UUID?
    private(set) var cloudStatus = CloudStatus.off

    var activeProfile: ExplorerProfile? {
        if let activeID, activeID == unreadableSelection { return nil }
        return profiles.first { $0.id == activeID } ?? profiles.first
    }

    var activeName: String {
        let english = defaults.bool(forKey: "english")
        return activeProfile?.displayName(english: english) ?? (english ? "Explorer" : "Explorador")
    }

    var avatar: String { activeProfile?.avatar ?? "🧑‍🚀" }
    var supportsCloudSync: Bool { makeCloud != nil }

    init(
        inMemory: Bool = false,
        storeURL: URL? = nil,
        defaults: UserDefaults = .standard,
        makeCloud: (() -> any ExplorerCloudStore)? = nil,
        currentCloudAccount: @escaping () -> NSObject? = { FileManager.default.ubiquityIdentityToken as? NSObject }
    ) {
        self.defaults = defaults
        self.inMemory = inMemory
        self.storeURL = storeURL
        let cloudConfigured = Bundle.main.object(forInfoDictionaryKey: "OrbitaICloudSync") as? String == "YES"
        self.makeCloud = makeCloud ?? (!inMemory && cloudConfigured ? { NSUbiquitousKeyValueStore.default } : nil)
        self.currentCloudAccount = currentCloudAccount
        activeID = defaults.string(forKey: Self.activeKey).flatMap(UUID.init(uuidString:))
        syncEnabled = self.makeCloud != nil && defaults.bool(forKey: Self.syncKey)
    }

    func load() async {
        guard isLoading else { return }
        if let loadTask {
            await loadTask.value
            return
        }
        let task = Task { await loadProfiles() }
        loadTask = task
        await task.value
        loadTask = nil
    }

    func select(_ id: UUID) {
        guard profiles.contains(where: { $0.id == id }) else { return }
        activeID = id
        defaults.set(id.uuidString, forKey: Self.activeKey)
    }

    func saveProfile(id: UUID?, name: String, avatar: String) {
        guard !isLoading else { return }
        let existing = id.flatMap { id in profiles.first { $0.id == id } }
        var profile = existing ?? ExplorerProfile()
        profile.name = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(24))
        profile.avatar = avatar
        profile.identityEdited = Date()
        save(profile)
        select(profile.id)
    }

    func setSyncEnabled(_ enabled: Bool) {
        guard !isLoading else { return }
        guard enabled else {
            stopCloudSync(status: .off)
            return
        }
        guard !syncEnabled else { return }
        guard makeCloud != nil, let account = currentCloudAccount(), account is NSSecureCoding,
              let archived = try? NSKeyedArchiver.archivedData(withRootObject: account, requiringSecureCoding: true)
        else {
            cloudStatus = .unavailable
            return
        }
        authorizedAccount = account
        defaults.set(archived, forKey: Self.syncAccountKey)
        defaults.set(true, forKey: Self.syncKey)
        syncEnabled = true
        startCloudSync()
    }

    func discover(_ id: String) {
        guard Self.destinations.contains(id) else { return }
        if isLoading {
            pendingDiscoveries.insert(id)
            return
        }
        updateActive { $0.discoveries.insert(id) }
    }

    func visitEvent(_ kind: String) {
        guard ["solar", "lunar", "conjunction", "transit"].contains(kind) else { return }
        updateActive { $0.events.insert(kind) }
    }

    func depth(for room: String) -> LearningDepth {
        guard let value = activeProfile?.museum?.roomDepths?[room]?.value else { return .discover }
        return LearningDepth(rawValue: value) ?? .discover
    }

    func setDepth(_ depth: LearningDepth, for room: String) {
        let current = activeProfile?.museum?.roomDepths?[room]?.value ?? LearningDepth.discover.rawValue
        guard current != depth.rawValue else { return }
        updateMuseum { museum in
            var depths = museum.roomDepths ?? [:]
            depths[room] = ExplorerPreference(value: depth.rawValue)
            museum.roomDepths = depths
        }
    }

    func completeActivity(_ id: String) {
        guard !hasCompleted(id) else { return }
        updateMuseum { museum in
            museum.activities = (museum.activities ?? []).union([id])
        }
    }

    func hasCompleted(_ id: String) -> Bool {
        activeProfile?.museum?.activities?.contains(id) == true
    }

    func ensureLessonOwner() -> UUID? {
        guard !isLoading, persistence != nil else { return nil }
        // Never redirect an unreadable active explorer to another family member.
        if let activeID, activeID == unreadableSelection { return nil }
        if let profile = activeProfile {
            if activeID != profile.id { select(profile.id) }
            return profile.id
        }
        guard !localSaveFailed else { return nil }
        let profile = ExplorerProfile()
        save(profile)
        select(profile.id)
        return profile.id
    }

    func lesson(_ lesson: LessonID) -> LessonProgress {
        activeProfile?.lessons?[lesson.rawValue] ?? LessonProgress()
    }

    @discardableResult
    func writeLesson(
        _ lesson: LessonID, owner: UUID, attempt: LessonAttempt,
        resolve: Bool = false, save: Bool = false, remove: Bool = false
    ) async -> Bool {
        guard !isLoading else { return false }
        let task = enqueueSave { persistence in
            guard var profile = self.profiles.first(where: { $0.id == owner }) else { return false }
            var progress = profile.lessons?[lesson.rawValue] ?? LessonProgress()
            guard progress.record(lesson, attempt: attempt, resolve: resolve, save: save, remove: remove)
            else { return false }

            func apply(to profile: inout ExplorerProfile) {
                if profile.lessons == nil { profile.lessons = [:] }
                profile.lessons?[lesson.rawValue] = progress
                if resolve {
                    var museum = profile.museum ?? MuseumProgress()
                    museum.activities = (museum.activities ?? []).union([lesson.rawValue])
                    profile.museum = museum
                }
            }

            apply(to: &profile)
            try await persistence.save(profile)
            // Only publish after the transaction succeeds. Preserve edits and profile
            // switches made while the persistence actor was writing.
            guard let index = self.profiles.firstIndex(where: { $0.id == owner }) else { return false }
            apply(to: &self.profiles[index])
            if resolve { self.publish(self.profiles[index]) }
            return true
        }
        return await task?.value ?? false
    }

    var armAngle: Double {
        min(100, max(0, activeProfile?.museum?.armAngle?.value ?? 0))
    }

    func saveArmAngle(_ degrees: Double) {
        guard degrees.isFinite else { return }
        let angle = min(100, max(0, degrees))
        guard armAngle != angle else { return }
        updateMuseum { $0.armAngle = ExplorerPreference(value: angle) }
    }

    func openISSQuiz() { pendingISSQuiz = true }

    func takeISSQuizRequest() -> Bool {
        defer { pendingISSQuiz = false }
        return pendingISSQuiz
    }

    func quiz(_ pack: String) -> QuizRun {
        activeProfile?.quizzes[pack] ?? QuizRun()
    }

    func answer(pack: String, question: String, choice: String, correct: Bool) {
        updateActive { profile in
            var run = profile.quizzes[pack, default: QuizRun()]
            guard !run.correct.contains(question) else { return }
            if correct {
                run.correct.insert(question)
                profile.stars.insert(question)
            } else {
                run.misses[question, default: []].insert(choice)
            }
            profile.quizzes[pack] = run
        }
    }

    func review(pack: String, question: String, allQuestions: Set<String>) {
        updateActive { profile in
            var run = profile.quizzes[pack, default: QuizRun()]
            guard run.correct.contains(question) else { return }
            run.reviewed.insert(question)
            run.misses.removeValue(forKey: question)
            if allQuestions.isSubset(of: run.reviewed) { profile.medals.insert(pack) }
            profile.quizzes[pack] = run
        }
    }

    func replay(_ pack: String) {
        updateActive { profile in
            profile.quizzes[pack] = QuizRun(round: profile.quizzes[pack, default: QuizRun()].round + 1)
        }
    }

    func earnQuest(_ quest: String, allQuests: Set<String>) {
        updateActive { profile in
            profile.stars.insert(quest)
            if allQuests.isSubset(of: profile.stars) { profile.medals.insert("field") }
        }
    }

    private func updateActive(_ changes: (inout ExplorerProfile) -> Void) {
        guard !isLoading else { return }
        if let activeID, activeID == unreadableSelection { return }
        let original = activeProfile ?? ExplorerProfile()
        var edited = original
        changes(&edited)
        guard edited != original else { return }
        save(edited)
        if activeID != edited.id { select(edited.id) }
    }

    private func updateMuseum(_ changes: (inout MuseumProgress) -> Void) {
        updateActive { profile in
            var museum = profile.museum ?? MuseumProgress()
            changes(&museum)
            profile.museum = museum
        }
    }

    private func loadProfiles() async {
        do {
            let store = try await Task.detached(priority: .userInitiated) { [inMemory, storeURL] in
                try ExplorerPersistence.open(inMemory: inMemory, storeURL: storeURL)
            }.value
            let loaded = try await store.loadProfiles()
            persistence = store
            profiles = loaded.profiles
            localSaveFailed = loaded.hasUnreadableRows
            if loaded.hasUnreadableRows, let activeID, !profiles.contains(where: { $0.id == activeID }) {
                // Require an explicit selection instead of showing a sibling’s work.
                unreadableSelection = activeID
            }
            sortProfiles()
        } catch {
            localSaveFailed = true
        }
        if syncEnabled { startCloudSync() }
        isLoading = false
        if !pendingDiscoveries.isEmpty {
            updateActive { $0.discoveries.formUnion(pendingDiscoveries) }
            pendingDiscoveries.removeAll()
        }
    }

    private func sortProfiles() {
        profiles.sort { ($0.created, $0.id.uuidString) < ($1.created, $1.id.uuidString) }
    }

    private func save(_ profile: ExplorerProfile, publish: Bool = true) {
        if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[index] = profile
        } else {
            profiles.append(profile)
            sortProfiles()
        }
        enqueueSave { persistence in
            // A queued lesson may have committed between submission and execution.
            guard let latest = self.profiles.first(where: { $0.id == profile.id }) else { return false }
            try await persistence.save(latest)
            return true
        }
        if publish { self.publish(profile) }
    }

    private func publish(_ profile: ExplorerProfile) {
        if cloudStatus == .active, let cloud, isCloudAccountAuthorized() {
            syncProfile(profile, to: cloud)
        }
    }

    @discardableResult
    private func enqueueSave(
        _ operation: @escaping @MainActor (ExplorerPersistence) async throws -> Bool
    ) -> Task<Bool, Never>? {
        guard let persistence else { return nil }
        let previousSave = saveTask
        pendingWrites += 1
        let task = Task {
            _ = await previousSave?.value
            defer {
                pendingWrites -= 1
                if pendingWrites == 0 { finishBackgroundSave() }
            }
            do {
                let committed = try await operation(persistence)
                if committed { localSaveFailed = false }
                return committed
            } catch {
                localSaveFailed = true
                return false
            }
        }
        saveTask = task
        return task
    }

    func waitForPendingSaves() async {
        _ = await saveTask?.value
    }

    func protectPendingSaves() {
        guard pendingWrites > 0, backgroundSave == .invalid else { return }
        backgroundSave = UIApplication.shared.beginBackgroundTask(withName: "Save explorer progress") { [weak self] in
            self?.finishBackgroundSave()
        }
    }

    private func finishBackgroundSave() {
        guard backgroundSave != .invalid else { return }
        UIApplication.shared.endBackgroundTask(backgroundSave)
        backgroundSave = .invalid
    }

    private func startCloudSync() {
        let session = UUID()
        cloudSession = session
        let center = NotificationCenter.default
        let refresh: @Sendable (Notification) -> Void = { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.cloudSession == session else { return }
                self.syncProfiles()
            }
        }
        notifications = PlayerNotifications(tokens: [
            center.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: nil, queue: nil) {
                [weak self] notification in
                let reason = notification.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int
                let sender = (notification.object as AnyObject?).map(ObjectIdentifier.init)
                Task { @MainActor [weak self] in
                    guard let self, self.cloudSession == session, let cloud = self.cloud,
                          sender == ObjectIdentifier(cloud) else { return }
                    self.cloudChanged(reason)
                }
            },
            center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: nil, using: refresh),
            center.addObserver(forName: .NSUbiquityIdentityDidChange, object: nil, queue: nil, using: refresh),
        ])
        syncProfiles()
    }

    private func stopCloudSync(status: CloudStatus) {
        syncEnabled = false
        cloudStatus = status
        defaults.removeObject(forKey: Self.syncKey)
        defaults.removeObject(forKey: Self.syncAccountKey)
        authorizedAccount = nil
        cloudSession = nil
        notifications = nil
        cloud = nil
        syncRetry?.cancel()
        syncRetry = nil
    }

    private func isCloudAccountAuthorized() -> Bool {
        guard let account = currentCloudAccount() else {
            cloudStatus = .unavailable
            return false
        }
        // Consent is tied to the account that was present when sync was enabled.
        if authorizedAccount == nil, let archived = defaults.data(forKey: Self.syncAccountKey) {
            authorizedAccount = try? NSKeyedUnarchiver.unarchivedObject(
                ofClasses: [type(of: account), account.classForCoder], from: archived
            ) as? NSObject
        }
        guard let authorizedAccount, account.isEqual(authorizedAccount) else {
            stopCloudSync(status: .accountChanged)
            return false
        }
        return true
    }

    private func cloudChanged(_ reason: Int?) {
        if reason == NSUbiquitousKeyValueStoreAccountChange {
            stopCloudSync(status: .accountChanged)
            return
        }
        guard let cloud, isCloudAccountAuthorized() else { return }
        switch reason {
        case NSUbiquitousKeyValueStoreQuotaViolationChange:
            syncRetry?.cancel()
            syncRetry = nil
            cloudStatus = .quotaReached
        case NSUbiquitousKeyValueStoreInitialSyncChange:
            cloudStatus = .pending
            syncRetry?.cancel()
            // iCloud rejected writes while downloading its first snapshot.
            // Retry the local profiles after giving the download time to finish.
            syncRetry = Task { @MainActor [weak self] in
                do {
                    try await Task.sleep(for: .seconds(10))
                } catch {
                    return
                }
                guard let self, !Task.isCancelled else { return }
                self.syncRetry = nil
                self.syncProfiles()
            }
        case NSUbiquitousKeyValueStoreServerChange:
            if cloudStatus == .active { mergeCloudProfiles(from: cloud) }
        default:
            break
        }
    }

    private func syncProfiles() {
        guard syncEnabled, isCloudAccountAuthorized(), syncRetry == nil, cloudStatus != .quotaReached,
              let cloud = cloud ?? makeCloud?() else { return }
        self.cloud = cloud
        guard cloud.synchronize() else {
            cloudStatus = .unavailable
            return
        }
        cloudStatus = .active
        mergeCloudProfiles(from: cloud)
        for profile in profiles { syncProfile(profile, to: cloud) }
    }

    private func mergeCloudProfiles(from cloud: any ExplorerCloudStore) {
        for (key, value) in cloud.dictionaryRepresentation where key.hasPrefix(Self.profilePrefix) {
            guard let data = value as? Data,
                  let remote = try? JSONDecoder().decode(ExplorerProfile.self, from: data),
                  key == Self.profilePrefix + remote.id.uuidString else { continue }
            let local = profiles.first { $0.id == remote.id }
            let merged = local?.merged(with: remote) ?? remote.cloudProfile
            if merged != local { save(merged, publish: false) }
            if merged.cloudProfile != remote, let payload = try? JSONEncoder().encode(merged.cloudProfile) {
                cloud.set(payload, forKey: key)
            }
        }
    }

    private func syncProfile(_ profile: ExplorerProfile, to cloud: any ExplorerCloudStore) {
        let key = Self.profilePrefix + profile.id.uuidString
        let decoded = cloud.data(forKey: key).flatMap { try? JSONDecoder().decode(ExplorerProfile.self, from: $0) }
        let remote = decoded?.id == profile.id ? decoded : nil
        let merged = remote.map { profile.merged(with: $0) } ?? profile
        if merged != profile { save(merged, publish: false) }
        if merged.cloudProfile != remote, let payload = try? JSONEncoder().encode(merged.cloudProfile) {
            cloud.set(payload, forKey: key)
        }
    }
}
