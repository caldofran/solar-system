import Foundation
import Testing
@testable import Whymu

struct HomeModelTests {
    @Test func oppositeEquatorialWindowsAlwaysAgreeWithTheGlobe() {
        for step in -48...48 {
            let model = HomeModel(position: Double(step) / 12)
            #expect(abs(hypot(model.house.x, model.house.y) - 1) < 1e-12)
            #expect(model.house.x == -model.lighthouse.x)
            #expect(model.house.y == -model.lighthouse.y)
            #expect(model.houseLight == -model.lighthouseLight)
            #expect(abs(model.houseLight + Double(model.house.x)) < 1e-12)
        }
    }

    @Test func twoHorizonsHaveOppositeDirections() {
        let sunrise = HomeModel(position: 3)
        let sunset = HomeModel(position: 1)
        #expect(abs(sunrise.houseLight) < 1e-12)
        #expect(abs(sunset.houseLight) < 1e-12)
        #expect(HomeModel(position: 3.1).houseLight > 0)
        #expect(HomeModel(position: 1.1).houseLight < 0)
        #expect(HomeModel(position: 0).houseLight == 1)
        #expect(HomeModel(position: 2).lighthouseLight == 1)
    }

    @Test func theRouteDoesNotAffectTheAnswer() {
        #expect(HomeModel.delta(from: 3, to: 0) == 1)
        #expect(HomeModel.delta(from: 0, to: 3) == -1)
        #expect(HomeModel.wrapped(-1) == 3)
        for turn in -4...4 {
            let pose = Double(turn)
            #expect(HomeModel.accepts(pose, choice: "day") == (turn % 4 == 0))
            #expect(!HomeModel.accepts(pose, choice: "night"))
            #expect(!HomeModel.accepts(pose, choice: nil))
        }
        #expect(!HomeModel.accepts(0.1, choice: "day"))
    }
}
