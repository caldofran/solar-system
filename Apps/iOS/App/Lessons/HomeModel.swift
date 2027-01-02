import Foundation

/// Equator seen from above the north pole. One unit is a quarter turn.
/// Sunlight comes from the left. No tilt, orbit, twilight or civil time.
struct HomeModel {
    let position: Double

    // Screen y points down. Positive time therefore moves counterclockwise.
    var angle: Double { position * .pi / 2 }
    var house: CGPoint { CGPoint(x: -cos(angle), y: sin(angle)) }
    var lighthouse: CGPoint { CGPoint(x: -house.x, y: -house.y) }

    /// The dot product with the direction to the Sun is the sine of
    /// its local altitude. Both windows use the same fixed light.
    var houseLight: Double { -house.x }
    var lighthouseLight: Double { -lighthouse.x }

    static func wrapped(_ position: Double) -> Double {
        let remainder = position.truncatingRemainder(dividingBy: 4)
        return remainder < 0 ? remainder + 4 : remainder
    }

    /// Follow the shortest arc across the noon seam, in either direction.
    static func delta(from: Double, to: Double) -> Double {
        let arc = (to - from).truncatingRemainder(dividingBy: 4)
        if arc > 2 { return arc - 4 }
        if arc < -2 { return arc + 4 }
        return arc
    }

    static func accepts(_ position: Double, choice: String?) -> Bool {
        wrapped(position) == 0 && choice == "day"
    }
}
