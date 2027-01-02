import ImageIO
import SwiftUI

struct HomeScene: View {
    let position: Double
    let covered: Bool
    let english: Bool
    let interactive: Bool
    let onMove: (Double) -> Void

    @Environment(\.lessonReduceMotion) private var reduced
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var surface: CGImage?
    @State private var turn: Double?
    @State private var showAxis = false

    var body: some View {
        VStack(spacing: 0) {
            scene
            if typeSize.isAccessibilitySize {
                HStack {
                    ForEach([true, false], id: \.self) { home in
                        label(home).frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(english ? "Fixed Sun on the left. Earth seen from the north pole."
                                   : "Sol fijo a la izquierda. Tierra vista desde el polo norte.")
        .accessibilityValue(description)
        .accessibilityIdentifier("lesson.home.globe")
        .onAppear { turn = position }
        .onChange(of: position) { _, value in
            showAxis = false
            move(to: value)
        }
        .task {
            surface = await PolarMap.image.value
        }
    }

    private func label(_ home: Bool) -> some View {
        Text(home ? (english ? "House" : "Casa") : (english ? "Lighthouse" : "Faro"))
            .font(.system(.subheadline, design: .rounded, weight: .heavy))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
    }

    private var scene: some View {
        GeometryReader { proxy in
            let layout = EarthLayout(proxy.size)
            ZStack {
                EarthDrawing(turn: turn ?? position, surface: surface, layout: layout,
                             covered: covered, showAxis: showAxis)
                if !typeSize.isAccessibilitySize {
                    ForEach([true, false], id: \.self) { home in
                        let box = layout.window(home)
                        label(home)
                            .padding(.horizontal, 6)
                            .background(.black.opacity(0.65), in: Capsule())
                            .position(x: box.midX, y: box.maxY - min(15, box.height * 0.21))
                    }
                }
                if interactive {
                    OrbitDrag(step: { onMove(HomeModel.wrapped(position + $0)) }) { start, point, ended in
                        track(start, point, ended, layout)
                    }
                    .frame(height: layout.mapHeight)
                    .frame(maxHeight: .infinity, alignment: .top)
                }
            }
        }
    }

    private var description: String {
        let index = Int(HomeModel.wrapped(position.rounded()))
        let labels: [String]
        if covered {
            labels = english ? ["left", "bottom", "right", "top"] : ["izquierda", "abajo", "derecha", "arriba"]
        } else {
            labels = english ? ["noon", "sunset", "midnight", "sunrise"] : ["mediodía", "anochecer", "medianoche", "amanecer"]
        }
        let pair = english ? "House, \(labels[index]). Lighthouse, \(labels[(index + 2) % 4])."
                           : "Casa, \(labels[index]). Faro, \(labels[(index + 2) % 4])."
        return covered ? pair + (english ? " Covered windows." : " Ventanas tapadas.") : pair
    }

    private func move(to value: Double) {
        let current = turn ?? position
        withAnimation(reduced ? nil : .easeInOut(duration: 0.28)) {
            turn = current + HomeModel.delta(from: current, to: value)
        }
    }

    private func track(_ start: CGPoint, _ point: CGPoint, _ ended: Bool, _ layout: EarthLayout) {
        let center = layout.center
        if hypot(start.x - layout.sun.x, start.y - layout.sun.y) < max(30, layout.sunRadius * 1.25) {
            showAxis = true
            return
        }
        showAxis = false
        let dx = start.x - center.x, dy = start.y - center.y
        let target: Double
        if hypot(dx, dy) < layout.radius * 0.4 {
            // At the pole the direction of a circular drag is undefined.
            target = position + (point.x - start.x) / layout.radius
        } else {
            let from = atan2(dy, dx)
            let to = atan2(point.y - center.y, point.x - center.x)
            target = position + (from - to) * 2 / .pi
        }
        let current = turn ?? position
        let next = current + HomeModel.delta(from: current, to: target)
        if ended {
            move(to: next.rounded())
            onMove(HomeModel.wrapped(next.rounded()))
        } else {
            turn = reduced ? next.rounded() : next
        }
    }
}

private struct EarthLayout {
    let size: CGSize
    let mapHeight: CGFloat
    let center, sun: CGPoint
    let radius, sunRadius: CGFloat

    init(_ size: CGSize) {
        self.size = size
        mapHeight = size.height * 0.71
        center = CGPoint(x: size.width * 0.62, y: mapHeight / 2)
        radius = max(1, min(mapHeight * 0.40, size.width * 0.28))
        sun = CGPoint(x: size.width * 0.14, y: center.y)
        sunRadius = min(size.width * 0.10, radius * 0.57)
    }

    func window(_ home: Bool) -> CGRect {
        let width = min(size.width * 0.465, 280)
        return CGRect(x: size.width / 2 + (home ? -width - 5 : 5),
                      y: mapHeight + 3, width: width, height: max(1, size.height - mapHeight - 4))
    }
}

private struct EarthDrawing: View, Animatable {
    nonisolated var turn: Double
    let surface: CGImage?
    let layout: EarthLayout
    let covered, showAxis: Bool

    nonisolated var animatableData: Double {
        get { turn }
        set { turn = newValue }
    }

    var body: some View {
        Canvas { context, _ in
            let model = HomeModel(position: turn)
            sunlight(&context)
            globe(&context, model)
            for house in [true, false] {
                let direction = house ? model.house : model.lighthouse
                let point = CGPoint(x: layout.center.x + direction.x * layout.radius,
                                    y: layout.center.y + direction.y * layout.radius)
                let size = min(23, max(13, layout.radius * 0.225))
                marker(&context, at: point, radius: size, house: house)
                let light = house ? model.houseLight : model.lighthouseLight
                window(context, house: house, horizontal: direction.y, light: light)
            }
        }
    }

    private func disc(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius,
                               width: radius * 2, height: radius * 2))
    }

    private func sunlight(_ context: inout GraphicsContext) {
        let s = layout.sun, r = layout.sunRadius
        let gold = Color(red: 1, green: 0.68, blue: 0.16)
        context.fill(disc(s, r * 2.3), with: .radialGradient(Gradient(colors: [gold.opacity(0.65), .clear]),
                                                            center: s, startRadius: r * 0.7, endRadius: r * 2.3))
        context.fill(disc(s, r), with: .radialGradient(Gradient(colors: [.white, .yellow, gold, .orange]),
                                                       center: s, startRadius: 0, endRadius: r * 1.15))
        let end = layout.center.x - layout.radius * 1.18
        for sign: CGFloat in [-1, 0, 1] {
            let y = s.y + sign * r * 0.68
            let start = s.x + r * 1.14
            guard end > start + 10 else { continue }
            var line = Path()
            line.move(to: CGPoint(x: start, y: y))
            line.addLine(to: CGPoint(x: end, y: y))
            line.move(to: CGPoint(x: end - 7, y: y - 5))
            line.addLine(to: CGPoint(x: end, y: y))
            line.addLine(to: CGPoint(x: end - 7, y: y + 5))
            context.stroke(line, with: .color(.yellow.opacity(0.85)), lineWidth: 2)
        }
    }

    private func globe(_ context: inout GraphicsContext, _ model: HomeModel) {
        let r = layout.radius, origin = layout.center
        let shape = disc(origin, r)
        context.fill(shape, with: .color(.blue))
        if let surface {
            var map = context
            map.translateBy(x: origin.x, y: origin.y)
            map.rotate(by: .radians(-model.angle))
            map.draw(Image(decorative: surface, scale: 1), in: CGRect(x: -r, y: -r, width: 2*r, height: 2*r))
        }
        let shadow = Color(red: 0.02, green: 0.05, blue: 0.17)
        let shade = Gradient(stops: [
            .init(color: .yellow.opacity(0.18), location: 0),
            .init(color: .cyan.opacity(0.16), location: 0.25),
            .init(color: .blue.opacity(0.3), location: 0.49),
            .init(color: shadow.opacity(0.73), location: 0.51),
            .init(color: shadow.opacity(0.90), location: 1)
        ])
        context.fill(shape, with: .linearGradient(shade, startPoint: CGPoint(x: origin.x - r, y: origin.y),
                                                 endPoint: CGPoint(x: origin.x + r, y: origin.y)))
        context.fill(shape, with: .radialGradient(Gradient(colors: [.clear, .cyan.opacity(0.28)]),
                                                 center: origin, startRadius: 0.90*r, endRadius: r))
        context.stroke(shape, with: .color(.cyan.opacity(0.8)), lineWidth: 1.5)
        var axis = Path()
        axis.move(to: CGPoint(x: origin.x - r * model.house.x, y: origin.y - r * model.house.y))
        axis.addLine(to: CGPoint(x: origin.x + r * model.house.x, y: origin.y + r * model.house.y))
        context.stroke(axis, with: .color(.white.opacity(0.7)), style: StrokeStyle(lineWidth: 1.5, dash: [4, 5]))
        if showAxis {
            context.fill(disc(origin, 23), with: .color(.black.opacity(0.75)))
            context.draw(Image(systemName: "arrow.counterclockwise.circle.fill"),
                         in: CGRect(x: origin.x - 20, y: origin.y - 20, width: 40, height: 40))
        } else {
            context.fill(disc(origin, 4), with: .color(.white))
        }
    }

    private func marker(_ context: inout GraphicsContext, at point: CGPoint, radius: CGFloat, house: Bool) {
        var c = context
        c.translateBy(x: point.x, y: point.y)
        c.scaleBy(x: radius / 20, y: radius / 20)
        let badge = disc(.zero, 20)
        c.fill(badge, with: .color(Color(red: 0.04, green: 0.11, blue: 0.20)))
        c.stroke(badge, with: .color(house ? .mint : .orange), lineWidth: 2.5)
        func rectangle(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
            c.fill(Path(CGRect(x: x, y: y, width: w, height: h)), with: .color(color))
        }
        let roof = Path { p in
            p.move(to: CGPoint(x: -14, y: -1))
            p.addLine(to: CGPoint(x: 0, y: -13))
            p.addLine(to: CGPoint(x: 14, y: -1))
            p.closeSubpath()
        }
        if house {
            rectangle(-10, -2, 20, 12, .white)
            rectangle(-3, 2, 6, 8, .blue)
            c.fill(roof, with: .color(.mint))
        } else {
            rectangle(-8, 10, 16, 2, .white)
            rectangle(-5, -4, 10, 14, .white)
            rectangle(-5, 1, 10, 4, .red)
            rectangle(-8, -6, 16, 3, .orange)
            rectangle(-4, -11, 8, 5, .yellow)
            rectangle(-5, -13, 10, 2, .red)
        }
    }

    private func window(_ context: GraphicsContext, house: Bool, horizontal: CGFloat, light: Double) {
        let box = layout.window(house)
        let frame = Path(roundedRect: box, cornerRadius: 16)
        var c = context
        c.clip(to: frame)
        if covered {
            c.fill(frame, with: .color(.indigo.opacity(0.45)))
            c.draw(Text("?").font(.title2.bold()).foregroundStyle(.white),
                   at: CGPoint(x: box.midX, y: box.minY + box.height * 0.28))
        } else {
            let night = light < -0.0001
            let sky: [Color] = night ? [.black, .indigo] : [.blue, .cyan, .white]
            c.fill(frame, with: .linearGradient(Gradient(colors: sky),
                                               startPoint: CGPoint(x: 0, y: box.minY),
                                               endPoint: CGPoint(x: 0, y: box.maxY)))
            let horizon = box.minY + box.height * 0.68
            if night {
                for i in 0..<18 {
                    let x = box.minX + box.width * CGFloat(i * 37 % 97) / 97
                    let y = box.minY + box.height * CGFloat(i * 13 % 47) / 80
                    c.fill(disc(CGPoint(x: x, y: y), CGFloat(i % 3 + 1) * 0.45), with: .color(.white))
                }
            } else {
                let sun = CGPoint(x: box.midX + horizontal * box.width * 0.36,
                                  y: horizon - light * box.height * 0.44)
                c.fill(disc(sun, box.height * 0.17), with: .color(.yellow))
                if abs(light) < 0.01 {
                    let arrow = horizontal < 0 ? "arrow.up.circle.fill" : "arrow.down.circle.fill"
                    c.draw(Image(systemName: arrow), in: CGRect(x: box.midX - 11, y: horizon - 30, width: 22, height: 22))
                }
            }
            c.fill(Path(CGRect(x: box.minX, y: horizon, width: box.width, height: box.height)),
                   with: .color(night ? .black.opacity(0.55) : .teal))
        }
        c.stroke(frame, with: .color(house ? .mint : .orange), lineWidth: 3)
        marker(&c, at: CGPoint(x: box.minX + 20, y: box.minY + 19), radius: 14, house: house)
    }
}
