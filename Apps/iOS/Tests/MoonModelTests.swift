import Foundation
import Testing
@testable import Whymu

struct MoonModelTests {
    @Test func oneMoonHasTwoViews() {
        let stops = [CGPoint(x: -1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 0), CGPoint(x: 0, y: -1)]
        for (index, point) in stops.enumerated() {
            let model = MoonModel(position: Double(index))
            #expect(abs(model.offset.x - point.x) < 1e-12)
            #expect(abs(model.offset.y - point.y) < 1e-12)
            #expect(abs(model.discFraction - [0, 0.5, 1, 0.5][index]) < 1e-12)
            #expect(model.litSphereFraction == 0.5)
            #expect(MoonModel.accepts(Double(index)) == (index == 1 || index == 3))
        }
        #expect(MoonModel(position: 1).brightLimb == -MoonModel(position: 3).brightLimb)
        #expect(!MoonModel.accepts(1.1))
        #expect(!MoonModel.accepts(.nan))
    }

    @Test func theDiscFollowsTheProjectedSunlightThroughoutTheOrbit() {
        // Count sunlit points on a projected disc independently of the ellipse.
        for step in 0...16 {
            let model = MoonModel(position: Double(step) / 4)
            let sun = model.offset
            var lit = 0, total = 0
            for i in -50...50 {
                for j in -50...50 where i*i + j*j < 2500 {
                    let x = Double(i) / 50, y = Double(j) / 50
                    let z = sqrt(max(0, 1 - x*x - y*y))
                    if sun.y * x + sun.x * z > 0 { lit += 1 }
                    total += 1
                }
            }
            #expect(abs(Double(lit) / Double(total) - model.discFraction) < 0.01)
            #expect(abs((1 - model.terminator) / 2 - model.discFraction) < 1e-12)
            #expect(model.litSphereFraction == 0.5)
        }
    }

    @Test func tiesFollowTheLastMovementIncludingAcrossNewMoon() {
        #expect(MoonModel.nearestStop(1.5, direction: 1) == 2)
        #expect(MoonModel.nearestStop(1.5, direction: -1) == 1)
        #expect(MoonModel.nearestStop(-0.5, direction: 1) == 0)
        #expect(MoonModel.nearestStop(-0.5, direction: -1) == 3)
        #expect(MoonModel.delta(from: 3, to: 0, direction: 1) == 1)
        #expect(MoonModel.delta(from: 0, to: 3, direction: -1) == -1)
        #expect(MoonModel.delta(from: 2, to: 0, direction: -1) == -2)
        #expect(MoonModel.delta(from: 2, to: 0, direction: 1) == 2)
    }

    @Test func aReplayedQuarterCannotOverwriteTheSavedPair() throws {
        let lesson = LessonID.moon
        var record = LessonProgress()
        for (pose, prediction) in [(3.0, "whole"), (1.0, "half")] {
            var draft = LessonAttempt(lesson)
            draft.prediction = prediction
            draft.move(lesson, to: 2)
            #expect(lesson.observed(draft))
            draft.phase = .challenge
            #expect(draft.position == 2 && draft.covered)
            draft.move(lesson, to: pose)
            draft.hints = 1
            draft.phase = .explore
            draft.move(lesson, to: 0)
            draft.phase = .challenge
            let restored = try JSONDecoder().decode(LessonAttempt.self, from: JSONEncoder().encode(draft))
            #expect(restored.answer == pose && restored.covered)
            #expect(restored.hints == 1 && restored.prediction == prediction)
            let resolved = record.record(lesson, attempt: restored, resolve: true, save: false, remove: false)
            #expect(resolved)
            let saved = record.record(lesson, attempt: restored, resolve: false, save: true, remove: false)
            #expect(saved)
            #expect(record.saved?.reference == 2 && record.saved?.result == 3)
            #expect(record.saved?.prediction == "whole")
            #expect(record.resolution?.result == pose)
        }
    }
}
