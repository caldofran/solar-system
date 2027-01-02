import SwiftUI

struct MoonScene: View {
    let position: Double
    let covered: Bool
    let english: Bool
    let interactive: Bool
    let direction: Int
    var challenge = false
    let onMove: (Double, Int) -> Void

    @Environment(\.lessonReduceMotion) private var reduced
    @State private var surface: CGImage?
    @State private var nearSide: CGImage?
    @State private var turn: Double?
    @State private var tracking: Double?
    @State private var lastDirection = 1

    private var curtain: Bool { covered || (challenge && tracking != nil) }

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 0) {
                Text(english ? "From space" : "Desde el espacio")
                    .frame(maxWidth: .infinity)
                Text(english ? "From Earth" : "Desde la Tierra")
                    .frame(maxWidth: .infinity)
            }
            .font(Lab.font("category"))
            .multilineTextAlignment(.center)

            GeometryReader { proxy in
                let layout = MoonLayout(proxy.size)
                ZStack(alignment: .leading) {
                    MoonDrawing(turn: turn ?? position, layout: layout,
                                surface: surface, nearSide: nearSide, covered: curtain)
                    if interactive {
                        OrbitDrag(step: { onMove(MoonModel.wrapped(position + $0), Int($0)) }) { _, point, ended in
                            drag(point, ended, layout)
                        }
                        .frame(width: layout.divider)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(english ? "From space. Sunlight from the left. Moon position."
                                   : "Desde el espacio. Luz del Sol desde la izquierda. Posición de la Luna.")
        .accessibilityValue(description)
        .accessibilityIdentifier("lesson.moon.views")
        .onAppear { turn = position }
        .onChange(of: position) { _, value in animate(to: value, direction: direction) }
        .task {
            surface = await PolarMap.image.value
            nearSide = await LunarTexture.image.value
        }
    }

    private var description: String {
        let index = Int(MoonModel.nearestStop(position, direction: direction))
        let places = english ? ["Left of Earth", "Below Earth", "Right of Earth", "Above Earth"]
                            : ["A la izquierda de la Tierra", "Debajo de la Tierra", "A la derecha de la Tierra", "Encima de la Tierra"]
        let geometry = places[index] + (english ? ". The left half faces the Sun. From Earth. "
                                                : ". La mitad izquierda mira al Sol. Desde la Tierra. ")
        if curtain { return geometry + (english ? "Covered." : "Tapada.") }
        let visible = english ? ["Dark disc", "Half bright", "Bright disc", "Half bright"]
                              : ["Disco oscuro", "Medio disco brillante", "Disco brillante", "Medio disco brillante"]
        return geometry + visible[index]
    }

    private func animate(to value: Double, direction: Int) {
        let current = turn ?? position
        withAnimation(reduced ? nil : .easeInOut(duration: 0.3)) {
            turn = current + MoonModel.delta(from: current, to: value, direction: direction)
        }
    }

    private func drag(_ point: CGPoint, _ ended: Bool, _ layout: MoonLayout) {
        let dx = point.x - layout.earth.x, dy = point.y - layout.earth.y
        let current = tracking ?? position
        var sense = tracking == nil ? direction : lastDirection
        var next = current
        if hypot(dx, dy) > layout.orbit * 0.25 {
            let target = atan2(dy, -dx) * 2 / .pi
            let change = MoonModel.delta(from: current, to: target, direction: sense)
            if abs(change) > 1e-10 { sense = change > 0 ? 1 : -1 }
            next += change
        }
        let stop = MoonModel.nearestStop(next, direction: sense)
        if ended {
            tracking = nil
            animate(to: stop, direction: sense)
            onMove(stop, sense)
        } else {
            tracking = next
            lastDirection = sense
            turn = reduced ? stop : next
        }
    }
}

private struct MoonLayout {
    let size: CGSize
    let earth, observer: CGPoint
    let orbit, moonRadius, earthRadius, discRadius, divider: Double

    init(_ size: CGSize) {
        self.size = size
        divider = size.width * 0.58
        earth = CGPoint(x: divider * 0.58, y: size.height / 2)
        observer = CGPoint(x: (divider + size.width) / 2, y: earth.y)
        orbit = max(1, min(size.height * 0.38, divider * 0.307))
        moonRadius = orbit * 0.222
        earthRadius = orbit * 0.32
        discRadius = min(size.height * 0.41, (size.width - divider) * 0.405)
    }
}

private struct MoonDrawing: View, Animatable {
    nonisolated var turn: Double
    let layout: MoonLayout
    let surface, nearSide: CGImage?
    let covered: Bool

    nonisolated var animatableData: Double {
        get { turn }
        set { turn = newValue }
    }

    var body: some View {
        Canvas { context, _ in
            let model = MoonModel(position: turn)
            let moon = CGPoint(x: layout.earth.x + layout.orbit * model.offset.x,
                               y: layout.earth.y + layout.orbit * model.offset.y)
            context.fill(Path(CGRect(x: layout.divider, y: 0, width: 1.5, height: layout.size.height)),
                         with: .color(Lab.controlEdge.opacity(0.55)))
            sunlight(&context, to: moon)
            orbit(&context, moon: moon)
            globe(context, center: layout.earth, radius: layout.earthRadius, earth: true)
            globe(context, center: moon, radius: layout.moonRadius, earth: false)
            if covered {
                curtain(context)
            } else {
                earthView(context, model)
            }
        }
    }

    private func box(_ p: CGPoint, _ r: Double) -> CGRect {
        CGRect(x: p.x - r, y: p.y - r, width: 2*r, height: 2*r)
    }

    private func sunlight(_ context: inout GraphicsContext, to moon: CGPoint) {
        let sun = CGPoint(x: 0, y: layout.earth.y)
        let radius = layout.orbit * 0.48
        let gold = Color.orange
        let glow = Path(ellipseIn: box(sun, radius * 2))
        context.fill(glow, with: .radialGradient(Gradient(colors: [gold.opacity(0.6), .clear]),
                                                 center: sun, startRadius: radius, endRadius: radius * 2))
        context.fill(Path(ellipseIn: box(sun, radius)),
                     with: .radialGradient(Gradient(colors: [.white, .yellow, gold]),
                                           center: sun, startRadius: 0, endRadius: radius))
        let length = min(7, layout.orbit * 0.08)
        // The fixed source remains legible even when the Moon is on the far side.
        if moon.x > layout.earth.x - layout.earthRadius {
            for i in -1...1 {
                let y = sun.y + Double(i) * layout.moonRadius * 0.63
                let end = layout.earth.x - layout.earthRadius * 1.15
                let beam = Path { p in
                    p.move(to: CGPoint(x: radius * 1.1, y: y))
                    p.addLine(to: CGPoint(x: end, y: y))
                    p.move(to: CGPoint(x: end - length, y: y - 0.65 * length))
                    p.addLine(to: CGPoint(x: end, y: y))
                    p.addLine(to: CGPoint(x: end - length, y: y + 0.65 * length))
                }
                context.stroke(beam, with: .color(Lab.warning), lineWidth: 1.6)
            }
        }
        for i in -1...1 {
            let y = moon.y + Double(i) * layout.moonRadius * 0.63
            let end = moon.x - layout.moonRadius * 1.15
            // Short arrows indicate direction in projection, never a path through Earth.
            let start = max(end - layout.orbit * 0.36, abs(y - sun.y) > radius ? 6 : radius * 1.05)
            let ray = Path { p in
                p.move(to: CGPoint(x: start, y: y))
                p.addLine(to: CGPoint(x: end, y: y))
                p.move(to: CGPoint(x: end - length, y: y - 0.65 * length))
                p.addLine(to: CGPoint(x: end, y: y))
                p.addLine(to: CGPoint(x: end - length, y: y + 0.65 * length))
            }
            context.stroke(ray, with: .color(Lab.warning.opacity(i == 0 ? 1 : 0.62)), lineWidth: 1.6)
        }
    }

    private func orbit(_ context: inout GraphicsContext, moon: CGPoint) {
        let earth = layout.earth
        context.stroke(Path(ellipseIn: box(earth, layout.orbit)),
                       with: .color(Lab.info.opacity(0.8)), style: StrokeStyle(lineWidth: 2, dash: [6, 6]))
        for stop in 0..<4 {
            let unit = MoonModel(position: Double(stop)).offset
            let center = CGPoint(x: earth.x + unit.x * layout.orbit, y: earth.y + unit.y * layout.orbit)
            let mark = Path(ellipseIn: box(center, max(4, layout.moonRadius * 0.32)))
            context.fill(mark, with: .color(Lab.canvas))
            context.stroke(mark, with: .color(Lab.secondary), lineWidth: 2)
        }
        // Parallel guides bracket the hemisphere facing the distant observer.
        let dx = (moon.x - earth.x) * layout.moonRadius / layout.orbit
        let dy = (moon.y - earth.y) * layout.moonRadius / layout.orbit
        for sign: Double in [-1, 1] {
            var line = Path()
            line.move(to: CGPoint(x: earth.x - dy * sign, y: earth.y + dx * sign))
            line.addLine(to: CGPoint(x: moon.x - dy * sign, y: moon.y + dx * sign))
            context.stroke(line, with: .color(Lab.action.opacity(0.82)), lineWidth: 1.5)
        }
    }

    private func globe(_ c: GraphicsContext, center: CGPoint, radius: Double, earth: Bool) {
        let bounds = box(center, radius)
        let shape = Path(ellipseIn: bounds)
        c.fill(shape, with: .color(earth ? .blue : Lab.label))
        if earth, let surface {
            c.draw(Image(decorative: surface, scale: 1), in: bounds)
        }
        let shade = Gradient(stops: [
            .init(color: .clear, location: 0),
            .init(color: .clear, location: 0.495),
            .init(color: Lab.canvas.opacity(0.84), location: 0.505),
            .init(color: Lab.canvas.opacity(0.97), location: 1)
        ])
        c.fill(shape, with: .linearGradient(shade, startPoint: CGPoint(x: bounds.minX, y: center.y),
                                            endPoint: CGPoint(x: bounds.maxX, y: center.y)))
        c.fill(shape, with: .radialGradient(Gradient(colors: [.clear, Lab.info.opacity(0.33)]),
                                            center: center, startRadius: radius * 0.58, endRadius: radius))
        c.stroke(shape, with: .color(earth ? Lab.info : Lab.action), lineWidth: earth ? 1.5 : 2.5)
    }

    private func earthView(_ context: GraphicsContext, _ model: MoonModel) {
        var c = context
        let center = layout.observer, radius = layout.discRadius
        let bounds = box(center, radius)
        let shape = Path(ellipseIn: bounds)
        c.fill(shape, with: .color(Lab.canvas))
        c.stroke(shape, with: .color(Lab.controlEdge), lineWidth: 2)
        guard model.discFraction > 0 else { return }
        // Trace the bright limb and return along the projected boundary of
        // daylight. Both arcs follow the same position as the sphere above.
        let limb = model.brightLimb * radius
        let boundary = limb * model.terminator
        let lit = Path { path in
            for i in 0...120 {
                let t = Double(i) * .pi / 120
                let point = CGPoint(x: center.x + limb * sin(t),
                                    y: center.y - radius * cos(t))
                if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            for i in (0...120).reversed() {
                let t = Double(i) * .pi / 120
                path.addLine(to: CGPoint(x: center.x + boundary * sin(t),
                                         y: center.y - radius * cos(t)))
            }
            path.closeSubpath()
        }
        c.clip(to: lit)
        c.fill(shape, with: .color(Lab.label))
        if let nearSide {
            c.draw(Image(decorative: nearSide, scale: 1), in: bounds)
        }
        c.fill(shape, with: .radialGradient(Gradient(colors: [.clear, Lab.canvas.opacity(0.32)]),
                                            center: center, startRadius: radius * 0.65, endRadius: radius))
    }

    private func curtain(_ context: GraphicsContext) {
        var c = context
        let center = layout.observer, radius = layout.discRadius
        let panel = Path(roundedRect: box(center, radius), cornerRadius: 18)
        c.clip(to: panel)
        let x = center.x - radius
        let fold = Gradient(colors: [Lab.raised, Lab.info.opacity(0.45), Lab.surface])
        c.fill(panel, with: .linearGradient(fold, startPoint: CGPoint(x: x, y: 0),
                                            endPoint: CGPoint(x: x + radius / 4, y: 0),
                                            options: .repeat))
        c.stroke(panel, with: .color(Lab.info), lineWidth: 3)
        c.fill(Path(ellipseIn: box(center, radius * 0.39)), with: .color(Lab.canvas))
        c.draw(Text("?").font(.system(size: radius * 0.55, weight: .heavy, design: .rounded))
            .foregroundStyle(Lab.label), at: center)
    }
}

// Orthographic projection of the bundled Solar System Scope lunar map.
// Keep the near side fixed under the phase mask. No image work per drag.
private enum LunarTexture {
    static let image = Task.detached(priority: .userInitiated) { () -> CGImage? in
        guard let map = await PlanetThumbnails.shared.image(for: "Moon")?.cgImage else { return nil }
        let width = map.width, height = map.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let loaded = bytes.withUnsafeMutableBytes { data in
            guard let c = CGContext(data: data.baseAddress, width: width, height: height,
                                    bitsPerComponent: 8, bytesPerRow: width * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            c.draw(map, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard loaded else { return nil }
        let size = 384
        return SolarArt.image(width: size, height: size) { x, y in
            let u = (Float(x) + 0.5) * 2 / Float(size) - 1
            let v = (Float(y) + 0.5) * 2 / Float(size) - 1
            let z2 = 1 - u*u - v*v
            guard z2 >= 0 else { return (0, 0, 0, 0) }
            let col = Int((0.5 + atan2(u, sqrt(z2)) / (2 * .pi)) * Float(width))
            let row = Int((0.5 + asin(v) / .pi) * Float(height))
            let value = Float(bytes[(row * width + col) * 4]) / 255
            return (value, value, value * 1.04, 1)
        }
    }
}
