import Foundation

/// A teaching camera, not an ephemeris. Its track runs from 0 to 100.
/// Projection changes the minor axis. The major axis and all radii stay fixed.
struct RingsModel {
    let position: Double

    // The small coin illustrates the same crossing over a wider arc so its
    // faces are recognizable. Both signed projections vanish at the same time.
    var ringProjection: Double { sin((50 - position) * 0.0113) }
    var coinProjection: Double { sin((50 - position) * .pi / 100) }

    static func snap(_ value: Double) -> Double {
        abs(value - 50) <= 3 ? 50 : min(100, max(0, value))
    }

    static func observation(_ position: Double) -> String {
        switch snap(position) {
        case 0..<15: "above"
        case 15..<50: "closing"
        case 50: "edge"
        case 71...: "below"
        default: "opening"
        }
    }

    static func positionName(_ position: Double, english: Bool) -> String {
        switch observation(position) {
        case "closing": english ? "Closing gap" : "El hueco se estrecha"
        case "opening": english ? "Narrow gap below" : "Hueco estrecho desde abajo"
        default: LessonID.rings.words(english).stops[stopIndex(position)]
        }
    }

    static func stopIndex(_ position: Double) -> Int {
        let view = snap(position)
        return view < 50 ? 0 : view > 50 ? 2 : 1
    }

    static func accepts(_ position: Double) -> Bool {
        (82...100).contains(position)
    }

    /// The latch belongs to one gesture, not to the stored position. A quick
    /// swipe may jump across 50 without delivering a sample in the snap zone.
    struct Drag {
        let start: Double
        let firstCrossing: Bool
        private(set) var latched = false

        mutating func update(_ value: Double) -> Double {
            if firstCrossing, abs(start - 50) > 3, (value - 50) * (start - 50) <= 0 {
                latched = true
            }
            return latched ? 50 : RingsModel.snap(value)
        }
    }
}
