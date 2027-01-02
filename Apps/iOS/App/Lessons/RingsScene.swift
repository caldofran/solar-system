import SwiftUI

struct RingsScene: View {
    let position: Double
    let firstCrossing: Bool
    let english: Bool
    let interactive: Bool
    @Binding var preview: Double?
    let onMove: (Double) -> Void
    @Environment(\.lessonReduceMotion) private var reduced

    var body: some View {
        SaturnDrawing(position: preview ?? position, interactive: interactive)
            .animation(reduced ? nil : .easeInOut(duration: 0.32), value: position)
            .overlay {
                if interactive {
                    CameraGesture(position: position, firstCrossing: firstCrossing, vertical: true,
                                  preview: $preview, onMove: onMove)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(english ? "Saturn and a coin" : "Saturno y una moneda")
            .accessibilityValue(description)
            .accessibilityIdentifier("lesson.rings.scene")
    }

    private var description: String {
        switch RingsModel.observation(position) {
        case "opening", "closing":
            RingsModel.positionName(position, english: english)
        case "above":
            english ? "Seen from above. The rings form an oval. The coin shows a star."
                : "Desde arriba. Los anillos forman un óvalo. La moneda muestra una estrella."
        case "edge":
            english ? "Edge on. The rings and the coin look like thin lines."
                : "De canto. Los anillos y la moneda parecen líneas finas."
        default:
            english ? "Seen from below. The oval opens again. The coin shows a crescent."
                : "Desde abajo. El óvalo vuelve a abrirse. La moneda muestra una luna."
        }
    }
}

struct RingsControl: View {
    let position: Double
    let firstCrossing: Bool
    let english: Bool
    @Binding var preview: Double?
    let onMove: (Double) -> Void
    @Environment(\.lessonReduceMotion) private var reduced
    @Environment(\.dynamicTypeSize) private var typeSize

    private var stops: [String] { LessonID.rings.words(english).stops }

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 12) {
                step(-10)
                GeometryReader { proxy in
                    let width = max(1, proxy.size.width - 46)
                    let x = width * (preview ?? position) / 100
                    ZStack(alignment: .leading) {
                        Capsule().fill(Lab.controlEdge).frame(height: 9)
                        Capsule().fill(Lab.action).frame(width: x + 23, height: 9)
                        Circle().fill(Lab.action).frame(width: 46, height: 46)
                            .overlay(Circle().strokeBorder(Lab.onAction, lineWidth: 4))
                            .offset(x: x)
                    }
                    .frame(height: 48)
                    .animation(reduced ? nil : .easeInOut(duration: 0.32), value: position)
                    .overlay {
                        CameraGesture(position: position, firstCrossing: firstCrossing, vertical: false,
                                      preview: $preview, onMove: onMove)
                    }
                }
                .frame(height: 48)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(english ? "Viewpoint" : "Punto de vista")
                .accessibilityValue(RingsModel.positionName(position, english: english))
                .accessibilityIdentifier("lesson.rings.slider")
                .accessibilityAdjustableAction { direction in
                    change(to: position + (direction == .increment ? 10 : -10))
                }
                step(10)
            }
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
            layout {
                ForEach(0..<3) { index in
                    let selected = (preview ?? position) == Double(index * 50)
                    Button { change(to: Double(index * 50)) } label: {
                        Text(stops[index])
                            .font(Lab.font("control"))
                            .foregroundStyle(selected ? Lab.action : Lab.secondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .underline(selected)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .contentShape(Rectangle())
                    }
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityIdentifier("lesson.stop.\(index)")
                    .hoverEffect(.highlight)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func change(to value: Double) {
        var move = RingsModel.Drag(start: position, firstCrossing: firstCrossing)
        onMove(move.update(value))
    }

    private func step(_ delta: Double) -> some View {
        let back = delta < 0
        return Button { change(to: position + delta) } label: {
            Image(systemName: back ? "chevron.up" : "chevron.down")
                .font(Lab.font("control"))
                .frame(width: 48, height: 48)
                .background(Lab.raised, in: Circle())
                .overlay(Circle().strokeBorder(Lab.controlEdge))
        }
        .hoverEffect(.highlight)
        .accessibilityLabel(back ? (english ? "Move viewpoint up" : "Subir el punto de vista")
                                  : (english ? "Move viewpoint down" : "Bajar el punto de vista"))
        .accessibilityIdentifier(back ? "lesson.previous" : "lesson.next")
        .disabled(back ? position <= 0 : position >= 100)
    }
}

/// A drag in either view updates one shared preview. Commit just once at release.
private struct CameraGesture: View {
    let position: Double
    let firstCrossing: Bool
    let vertical: Bool
    @Binding var preview: Double?
    let onMove: (Double) -> Void
    @State private var gesture: RingsModel.Drag?

    private func step(_ delta: Double) {
        var drag = RingsModel.Drag(start: position, firstCrossing: firstCrossing)
        onMove(drag.update(position + 10 * delta))
    }

    var body: some View {
        GeometryReader { proxy in
            let arrows: ((Double) -> Void)? = vertical ? { step($0) } : nil
            OrbitDrag(reserveEdges: vertical, step: arrows) { start, point, ended in
                var drag = gesture ?? RingsModel.Drag(start: position, firstCrossing: firstCrossing)
                let value = vertical
                    ? drag.start + 100 * (point.y - start.y) / max(1, proxy.size.height * 0.68)
                    : 100 * (point.x - 23) / max(1, proxy.size.width - 46)
                let next = drag.update(value)
                if ended {
                    gesture = nil
                    preview = nil
                    onMove(next)
                } else {
                    gesture = drag
                    preview = next
                }
            }
            .onTapGesture { location in
                guard !vertical else { return }
                var tap = RingsModel.Drag(start: position, firstCrossing: firstCrossing)
                let track = 100 * (location.x - 23) / max(1, proxy.size.width - 46)
                onMove(tap.update(track))
            }
        }
        .onDisappear {
            if gesture != nil { preview = nil }
            gesture = nil
        }
    }
}

/// Orthographic illustration. The back semicircles pass behind the globe.
/// The front ones cross the lower hemisphere from above, the upper from below.
private struct SaturnDrawing: View, Animatable {
    nonisolated var position: Double
    let interactive: Bool

    nonisolated var animatableData: Double {
        get { position }
        set { position = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let model = RingsModel(position: position)
            let rail = interactive ? min(56, size.width * 0.13) : 0
            let width = size.width - rail
            let scale = min(width / 480, size.height / 258)
            guard scale > 0 else { return }
            var globe = context
            globe.translateBy(x: width / 2, y: size.height * 0.48)
            globe.scaleBy(x: scale, y: scale)
            let tilt = model.ringProjection
            if abs(tilt) > 0.002 { rings(globe, projection: -tilt) }
            planet(globe, tilt: tilt)
            if abs(tilt) > 0.002 {
                rings(globe, projection: tilt)
            } else {
                // A minimum line width keeps the thin material visible edge-on.
                globe.fill(Path(CGRect(x: -225, y: -1, width: 450, height: 2)), with: .color(gold))
            }
            if interactive && abs(tilt) > 0.13 {
                let gap = Path(ellipseIn: CGRect(x: 104, y: -30 * abs(tilt), width: 16, height: 60 * abs(tilt)))
                globe.stroke(gap, with: .color(Lab.action), lineWidth: 2 / scale)
            }
            let radius = min(width * 0.079, size.height * 0.118)
            var token = context
            token.translateBy(x: radius * 1.24, y: size.height - radius * 1.13)
            token.scaleBy(x: radius / 100, y: radius / 100)
            coin(token, projection: model.coinProjection)
            if interactive { marker(context, size: size, rail: rail) }
        }
    }

    private let gold = Color(red: 1, green: 0.85, blue: 0.60)
    private let umber = Color(red: 0.49, green: 0.24, blue: 0.16)

    private func pigment(_ hex: Int) -> Color {
        Color(red: Double(hex >> 16) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }

    private func disc(_ radius: Double) -> Path {
        Path(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2))
    }

    private func rings(_ context: GraphicsContext, projection: Double) {
        var c = context
        c.scaleBy(x: 1, y: projection)
        c.clip(to: Path(CGRect(x: -230, y: 0, width: 460, height: 230)))
        // Concentric annuli in planet radii (100 units). Draw in their own
        // plane before projecting so the band widths foreshorten together.
        let bands: [(Double, Double, Int)] = [
            (124, 128, 0x8e8072), (129, 137, 0xb69b81), (138, 144, 0xedc493),
            (145, 153, 0xd7a26f), (153, 182, 0xf2c991), (182, 188, 0xffe6b6),
            (188, 191, 0xe7a869), (197, 201, 0xad7d55), (202, 217, 0xe4b983),
            (218, 221, 0xffdfae), (224, 225, 0xe8a669),
        ]
        for (inner, outer, tone) in bands {
            c.stroke(disc((inner + outer) / 2), with: .color(pigment(tone)), lineWidth: outer - inner)
        }
        for i in 0..<62 {
            let r = 126 + Double((i * 73) % 941) / 10
            if r > 191 && r < 197 { continue }
            let color = i.isMultiple(of: 3) ? Color.white.opacity(0.52) : umber.opacity(0.30)
            c.stroke(disc(r), with: .color(color), lineWidth: 0.35 + Double(i % 5) * 0.13)
        }
    }

    private func planet(_ context: GraphicsContext, tilt: Double) {
        var c = context
        c.scaleBy(x: 1, y: 0.93)
        let globe = disc(100)
        c.fill(globe, with: .color(pigment(0xa85945)))
        let latitudes: [(Double, Int)] = [
            (0.90, 0xce7953), (0.78, 0xe79860), (0.69, 0xbc6c45), (0.64, 0xe9985d),
            (0.48, 0xf5b978), (0.34, 0xe59357), (0.29, 0xffcc88), (0.13, 0xf9bd79),
            (0.08, 0xffdb9c), (-0.12, 0xffc97f), (-0.26, 0xefad6c), (-0.31, 0xfed18c),
            (-0.43, 0xd8935d), (-0.50, 0xf6be7e), (-0.65, 0xd28a52), (-0.71, 0xecad74),
            (-0.84, 0xc68659), (-0.91, 0x96685a), (-0.97, 0xa47756),
        ]
        for (latitude, color) in latitudes {
            c.fill(cap(latitude, tilt), with: .color(pigment(color)))
        }
        c.clip(to: globe)
        let daylight = Gradient(stops: [
            .init(color: pigment(0xfff7ce).opacity(0.53), location: 0),
            .init(color: gold.opacity(0.12), location: 0.48),
            .init(color: umber.opacity(0.24), location: 0.73),
            .init(color: pigment(0x371b38).opacity(0.92), location: 1)
        ])
        c.fill(globe, with: .radialGradient(daylight, center: CGPoint(x: -46, y: -46),
                                            startRadius: 2, endRadius: 165))
        c.stroke(globe, with: .color(gold.opacity(0.4)), lineWidth: 2)
    }

    /// The visible portion of a latitude circle ends where its depth is zero.
    /// Close along the limb, or project a whole polar cap when the pole faces us.
    private func cap(_ latitude: Double, _ tilt: Double) -> Path {
        let cosine = sqrt(1 - tilt * tilt)
        let r = sqrt(1 - latitude * latitude)
        let projection = CGAffineTransform(a: 100 * r, b: 0, c: 0, d: 100 * r * tilt,
                                           tx: 0, ty: 100 * latitude * cosine)
        if abs(latitude) >= cosine {
            let path = latitude > 0 ? disc(100) : Path()
            if latitude * tilt < 0 {
                let polar = disc(1).applying(projection)
                return latitude > 0 ? path.subtracting(polar) : polar
            }
            return path
        }
        let edge = asin(latitude * tilt / (cosine * r))
        let limb = asin(latitude / cosine)
        var path = Path()
        if abs(tilt) > 0.0001 {
            path.addArc(center: .zero, radius: 1, startAngle: .radians(edge), endAngle: .radians(.pi - edge),
                        clockwise: false, transform: projection)
        }
        path.addArc(center: .zero, radius: 100, startAngle: .radians(.pi - limb), endAngle: .radians(2 * .pi + limb),
                    clockwise: false)
        path.closeSubpath()
        return path
    }

    private func coin(_ context: GraphicsContext, projection: Double) {
        var c = context
        let ratio = abs(projection)
        let halfThickness = 7 * sqrt(max(0, 1 - ratio * ratio))
        if projection < 0 { c.scaleBy(x: 1, y: -1) }
        let edge = Gradient(colors: [umber, gold, .orange, umber])
        let side = Path(CGRect(x: -100, y: -halfThickness, width: 200, height: 2 * halfThickness))
        let metal = GraphicsContext.Shading.linearGradient(edge, startPoint: CGPoint(x: -100, y: 0),
                                                          endPoint: CGPoint(x: 100, y: 0))
        c.fill(side, with: metal)
        guard ratio > 0.001 else { return }
        c.translateBy(x: 0, y: halfThickness)
        var face = c
        face.scaleBy(x: 1, y: ratio)
        face.fill(disc(100), with: metal)
        c.translateBy(x: 0, y: -2 * halfThickness)
        c.scaleBy(x: 1, y: ratio)
        let shine = Gradient(colors: [pigment(0xfff8b8), pigment(0xf4c562), pigment(0xb7601f)])
        c.fill(disc(100), with: .linearGradient(shine, startPoint: CGPoint(x: -65, y: -70),
                                                endPoint: CGPoint(x: 70, y: 70)))
        c.stroke(disc(97), with: .color(gold), lineWidth: 5)
        c.stroke(disc(86), with: .color(umber.opacity(0.65)), style: StrokeStyle(lineWidth: 4, dash: [4, 5]))
        let relief = Image(systemName: projection < 0 ? "moon.fill" : "star.fill")
        let shape = CGRect(x: -61, y: -61, width: 122, height: 122)
        var symbol = c.resolve(relief)
        symbol.shading = .color(umber)
        c.draw(symbol, in: shape.offsetBy(dx: 2, dy: 5))
        symbol.shading = .color(pigment(0xfff1ac))
        c.draw(symbol, in: shape)
    }

    private func marker(_ context: GraphicsContext, size: CGSize, rail: Double) {
        var c = context
        c.translateBy(x: size.width - rail / 2, y: size.height / 2)
        let extent = size.height * 0.34
        let radius = rail * 0.35
        var line = Path()
        line.move(to: CGPoint(x: 0, y: -extent))
        line.addLine(to: CGPoint(x: 0, y: extent))
        c.stroke(line, with: .color(Lab.action.opacity(0.6)), style: StrokeStyle(lineWidth: 2, dash: [3, 5]))
        for y in [-extent, 0, extent] {
            c.fill(disc(4).offsetBy(dx: 0, dy: y), with: .color(Lab.action))
        }
        c.translateBy(x: 0, y: extent * (position - 50) / 50)
        c.fill(disc(radius * 1.3), with: .color(Lab.action.opacity(0.2)))
        c.fill(disc(radius), with: .color(Lab.action))
        c.stroke(disc(radius), with: .color(.white.opacity(0.75)), lineWidth: 1.5)
        var arrow = c.resolve(Image(systemName: "chevron.up.chevron.down"))
        arrow.shading = .color(Lab.onAction)
        c.draw(arrow, in: CGRect(x: -radius * 0.51, y: -radius * 0.65, width: radius * 1.02, height: radius * 1.30))
    }
}
