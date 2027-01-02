import Testing
@testable import Whymu

struct RingsModelTests {
    @Test func aSingleViewpointGovernsBothObjects() {
        for step in 0...50 {
            let upper = RingsModel(position: Double(step))
            let lower = RingsModel(position: 100 - Double(step))
            #expect(upper.ringProjection == -lower.ringProjection)
            #expect(upper.coinProjection == -lower.coinProjection)
            #expect(upper.ringProjection >= 0)
            #expect(upper.coinProjection >= 0)
            if step > 0 {
                let previous = RingsModel(position: Double(step - 1))
                #expect(upper.ringProjection < previous.ringProjection)
                #expect(upper.coinProjection < previous.coinProjection)
            }
        }
        let edge = RingsModel(position: 50)
        #expect(edge.ringProjection == 0)
        #expect(edge.coinProjection == 0)
    }

    @Test func firstDragPausesEvenAfterReversingUntilRelease() {
        var drag = RingsModel.Drag(start: 0, firstCrossing: true)
        #expect(drag.update(31) == 31)
        #expect(drag.update(92) == 50)
        #expect(drag.update(20) == 50)
        var resumed = RingsModel.Drag(start: 50, firstCrossing: false)
        #expect(resumed.update(60) == 60)
        #expect(resumed.update(110) == 100)
        #expect(resumed.update(10) == 10)
        var reverse = RingsModel.Drag(start: 100, firstCrossing: true)
        #expect(reverse.update(15) == 50)
        #expect(reverse.update(90) == 50)
    }

    @Test func seeingTheOtherSideIsDifferentFromSolvingTheChallenge() {
        #expect(RingsModel.snap(46.99) == 46.99)
        #expect(RingsModel.snap(47) == 50)
        #expect(RingsModel.snap(53) == 50)
        #expect(RingsModel.snap(53.01) == 53.01)
        #expect(RingsModel.observation(70.99) == "opening")
        #expect(RingsModel.observation(71) == "below")
        for value in [0, 18, 50, 71, 81.99, 101, Double.nan] {
            #expect(!RingsModel.accepts(value))
        }
        #expect(RingsModel.accepts(82))
        #expect(RingsModel.accepts(100))
    }

    @Test func aPredictionNeverAwardsOrPreventsCredit() {
        let lesson = LessonID.rings
        for prediction in ["oval", "line", nil] {
            var attempt = LessonAttempt(lesson)
            attempt.move(lesson, to: 50)
            attempt.prediction = prediction
            attempt.move(lesson, to: 71)
            #expect(lesson.observed(attempt))
            attempt.phase = .challenge
            #expect(attempt.position == 50)
            for value in [0.0, 50, 81.99, 82, 100] {
                attempt.move(lesson, to: value)
                #expect(lesson.accepts(attempt) == (value >= 82))
            }
            var record = LessonProgress()
            let success = record.record(lesson, attempt: attempt, resolve: true, save: false, remove: false)
            let saved = record.record(lesson, attempt: attempt, resolve: false, save: true, remove: false)
            #expect(success && saved)
            #expect(record.saved?.reference == 50 && record.saved?.result == 100)
            #expect(record.saved?.prediction == prediction)
        }
    }
}
