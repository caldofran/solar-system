import Foundation

/// A teaching orbit viewed from the north, in quarter turns from conjunction.
/// Light is parallel, from the left. We project the directions into the plane
/// and omit eclipses, libration and earthshine.
struct MoonModel {
    let position: Double

    // Screen y points down. The waxing half of the orbit passes below Earth.
    var offset: CGPoint {
        let angle = position * .pi / 2
        return CGPoint(x: -cos(angle), y: sin(angle))
    }

    var litSphereFraction: Double { 0.5 }

    /// The Moon-to-Earth direction is -offset. Its dot product with the
    /// light direction (-1, 0) gives the cosine of the phase angle.
    var discFraction: Double { (1 + offset.x) / 2 }

    /// In this north-up Earth view the sunlit limb switches sides at syzygy.
    /// The projected terminator is a half-ellipse. Its signed horizontal
    /// radius is relative to that limb (+1 for new, -1 for full).
    var brightLimb: Double { offset.y >= 0 ? 1 : -1 }
    var terminator: Double { 1 - 2 * discFraction }

    static func wrapped(_ position: Double) -> Double {
        let value = position.truncatingRemainder(dividingBy: 4)
        return value < 0 ? value + 4 : value
    }

    static func nearestStop(_ position: Double, direction: Int) -> Double {
        let lower = floor(position)
        let fraction = position - lower
        let up = abs(fraction - 0.5) < 1e-10 ? direction > 0 : fraction > 0.5
        return wrapped(lower + (up ? 1 : 0))
    }

    static func delta(from: Double, to: Double, direction: Int) -> Double {
        let arc = wrapped(to - from)
        if arc == 2 { return direction > 0 ? 2 : -2 }
        return arc > 2 ? arc - 4 : arc
    }

    static func accepts(_ position: Double) -> Bool {
        position == 1 || position == 3
    }
}
