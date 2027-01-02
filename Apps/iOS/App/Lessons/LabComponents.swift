import AVFoundation
import SwiftUI

extension EnvironmentValues {
    var lessonReduceMotion: Bool {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-LessonReduceMotion") { return true }
        #endif
        return accessibilityReduceMotion
    }
}

// Native adapter for docs/design/tokens.json. Rounded system styles follow Dynamic Type.
enum Lab {
    static let canvas = color(0x11141B)
    static let surface = color(0x1B212C)
    static let raised = color(0x252E3D)
    static let decorativeRule = color(0x374356)
    static let label = color(0xF6F8FF)
    static let secondary = color(0xB5C2D7)
    static let action = color(0x68E4D3)
    static let onAction = color(0x08252C)
    static let selection = color(0x183234)
    static let hint = color(0x203D40)
    static let warning = color(0xFFCB83)
    static let info = color(0x8EBDFA)
    static let destructive = color(0xFFAB97)
    static let focus = color(0xB7DCFF)
    static let controlEdge = color(0x8495AE)
    static let disabled = color(0x313B4B)

    private static func color(_ rgb: UInt32) -> Color {
        Color(red: Double(rgb >> 16) / 255, green: Double(rgb >> 8 & 255) / 255, blue: Double(rgb & 255) / 255)
    }

    static func font(_ role: String) -> Font {
        switch role {
        case "title", "instruction": .system(.largeTitle, design: .rounded, weight: .heavy)
        case "section": .system(.title, design: .rounded, weight: .heavy)
        case "card": .system(.title2, design: .rounded, weight: .heavy)
        case "body": .system(.title3, design: .rounded, weight: .medium)
        case "primary": .system(.title3, design: .rounded, weight: .heavy)
        case "control": .system(.headline, design: .rounded, weight: .bold)
        case "category": .system(.subheadline, design: .rounded, weight: .heavy)
        default: .system(.body, design: .rounded, weight: .semibold)
        }
    }
}

struct LabButtonStyle: ButtonStyle {
    var primary = false
    @Environment(\.isEnabled) private var enabled
    @Environment(\.isFocused) private var focused
    @Environment(\.lessonReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Lab.font(primary ? "primary" : "control"))
            .multilineTextAlignment(.center)
            .foregroundStyle(enabled ? (primary ? Lab.onAction : Lab.label) : Lab.secondary)
            .padding(.horizontal, primary ? 30 : 21)
            .padding(.vertical, 8)
            .frame(minWidth: 48, minHeight: primary ? 60 : 50)
            .background(enabled ? (primary ? Lab.action : Lab.raised) : Lab.disabled, in: Capsule())
            .overlay {
                Capsule().strokeBorder(primary ? .clear : Lab.controlEdge, lineWidth: 1.5)
                if focused { Capsule().inset(by: -3).stroke(Lab.focus, lineWidth: 3) }
            }
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
            .hoverEffect(.highlight)
    }
}

struct LessonHeader: View {
    let back: String
    let phase: LessonPhase
    let english: Bool
    let profile: String
    let onBack: () -> Void
    let onLanguage: () -> Void
    let onProfile: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                backButton.frame(minWidth: 180, maxWidth: .infinity, alignment: .leading)
                progress.frame(minWidth: 330, maxWidth: 386)
                tools.frame(minWidth: 180, maxWidth: .infinity, alignment: .trailing)
            }
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    backButton
                    Spacer(minLength: 0)
                    tools
                }
                progress
            }
        }
        .font(Lab.font("control"))
        .foregroundStyle(Lab.label)
        .buttonStyle(.plain)
        .frame(minHeight: 64)
    }

    private var backButton: some View {
        Button(action: onBack) {
            Label(back, systemImage: "arrow.left")
                .frame(minWidth: 48, minHeight: 48)
                .contentShape(Rectangle())
        }
        .keyboardShortcut(.cancelAction)
        .accessibilityIdentifier("lesson.back")
        .hoverEffect(.highlight)
    }

    private var tools: some View {
        HStack(spacing: 8) {
            Button(action: onLanguage) {
                Text(english ? "ES" : "EN").padding(.horizontal, 8)
                    .frame(minWidth: 48, minHeight: 48)
                    .background(Lab.surface, in: Capsule())
            }
            .accessibilityLabel(english ? "Switch to Spanish" : "Cambiar a inglés")
            .accessibilityIdentifier("lesson.language")
            .hoverEffect(.highlight)
            Button(action: onProfile) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        avatar
                        Text(profile).fixedSize()
                        Image(systemName: "chevron.down").font(.caption.bold())
                    }.padding(.trailing, 12)
                    avatar
                }
                .padding(6)
                .frame(minWidth: 48, minHeight: 48)
                .background(Lab.surface, in: Capsule())
            }
            .accessibilityLabel(english ? "Explorer, \(profile)" : "Explorador, \(profile)")
            .accessibilityIdentifier("lesson.profile")
            .hoverEffect(.highlight)
        }
    }

    private var avatar: some View {
        Text(profile.prefix(1).uppercased())
            .foregroundStyle(Lab.onAction)
            .frame(width: 36, height: 36)
            .background(Lab.action, in: Circle())
            .accessibilityHidden(true)
    }

    private var progress: some View {
        let phases = LessonPhase.allCases
        let current = phases.firstIndex(of: phase) ?? 0
        let names = english ? ["Explore", "Challenge", "Finding"] : ["Explora", "Reto", "Hallazgo"]
        return VStack(spacing: 6) {
            HStack(spacing: 8) {
                ForEach(names.indices, id: \.self) { index in
                    Capsule().fill(index <= current ? Lab.action : Lab.decorativeRule).frame(height: 7)
                }
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    ForEach(names.indices, id: \.self) { index in
                        Text(names[index]).fixedSize()
                            .fontWeight(index == current ? .heavy : .semibold)
                            .foregroundStyle(index == current ? Lab.action : Lab.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                Text(names[current]).foregroundStyle(Lab.action)
            }
        }
        .font(Lab.font("meta"))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(names[current])
        .accessibilityValue(english ? "\(current + 1) of 3" : "\(current + 1) de 3")
        .accessibilityAddTraits(.isHeader)
    }
}

struct ExperimentCanvas<Content: View>: View {
    let label: String
    let caption: String
    let reset: (() -> Void)?
    let english: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Text(label)
                    .font(Lab.font("meta"))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Lab.canvas.opacity(0.8), in: Capsule())
                Spacer(minLength: 0)
                if let reset {
                    Button(action: reset) {
                        Label(english ? "Reset" : "Reiniciar", systemImage: "arrow.counterclockwise")
                            .font(Lab.font("meta"))
                            .padding(.horizontal, 14)
                            .frame(minHeight: 48)
                            .background(Lab.canvas.opacity(0.8), in: Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("lesson.reset")
                    .hoverEffect(.highlight)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            content().frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(caption)
                .font(.system(.footnote, design: .rounded, weight: .semibold))
                .foregroundStyle(Lab.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
        }
        .foregroundStyle(Lab.label)
        .background {
            LinearGradient(colors: [Lab.surface, Lab.info.opacity(0.13), Lab.surface],
                           startPoint: .top, endPoint: .bottom)
                .background(Lab.canvas)
                .overlay {
                    Canvas { context, size in
                        for i in 1...96 {
                            let x = size.width * (Double(i) * 0.75487766).truncatingRemainder(dividingBy: 1)
                            let y = size.height * (Double(i) * 0.56984029).truncatingRemainder(dividingBy: 1)
                            let side: CGFloat = i.isMultiple(of: 7) ? 2 : 1
                            context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: side, height: side)),
                                         with: .color(Lab.label.opacity(0.45)))
                        }
                    }.accessibilityHidden(true)
                }
        }
        .clipShape(.rect(cornerRadius: 30))
        .overlay(RoundedRectangle(cornerRadius: 30).strokeBorder(Lab.decorativeRule, lineWidth: 1.5))
    }
}

struct GuidePanel: View {
    let title: String
    let text: String
    let action: String?
    let english: Bool
    var spokenPrompt: String? = nil
    @AppStorage("museum.showGuide") private var showGuide = true
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.isEnabled) private var enabled
    @State private var reader: AVSpeechSynthesizer?
    @State private var listening = false
    @State private var unavailable = false

    private var script: String {
        [spokenPrompt ?? title, text, action].compactMap { $0 }.joined(separator: "\n")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    bird.fixedSize()
                    Spacer(minLength: 0)
                    narration.fixedSize()
                }
                VStack(alignment: .leading, spacing: 8) {
                    bird
                    narration
                }
            }
            if unavailable {
                Text(english ? "Voice unavailable. Follow the text below." : "Voz no disponible. Sigue el texto de abajo.")
                    .font(Lab.font("meta")).foregroundStyle(Lab.warning)
            }
            Text(title).font(Lab.font("section")).accessibilityAddTraits(.isHeader)
            if !text.isEmpty {
                Text(text).font(Lab.font("body")).lineSpacing(4)
            }
            if let action {
                Label(action, systemImage: "hand.draw")
                    .font(Lab.font("control"))
                    .foregroundStyle(Lab.action)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Lab.hint, in: .rect(cornerRadius: 18))
            }
        }
        .foregroundStyle(Lab.label)
        .fixedSize(horizontal: false, vertical: true)
        .task(id: script) {
            guard listening else { return }
            reader?.stopSpeaking(at: .immediate)
            // Read only a settled observation. SwiftUI cancels this delay on the next change.
            do { try await Task.sleep(for: .milliseconds(420)) } catch { return }
            if listening { speak() }
        }
        .onChange(of: english) { unavailable = false }
        .onChange(of: scenePhase) { if scenePhase != .active { stop() } }
        .onChange(of: enabled) { if !enabled { stop() } }
        .onDisappear { stop() }
    }

    @ViewBuilder private var bird: some View {
        if showGuide {
            HStack(spacing: 8) {
                // Whymu's original artwork from docs/design/assets/Pliegue.svg, unmodified.
                Image("Pliegue").resizable().scaledToFit().frame(width: 68).accessibilityHidden(true)
                Text("Pliegue").font(Lab.font("card"))
            }
        }
    }

    private var narration: some View {
        HStack(spacing: 8) {
            if listening {
                Button(action: speak) {
                    Label(english ? "Repeat" : "Repetir", systemImage: "arrow.counterclockwise")
                        .labelStyle(.iconOnly)
                        .frame(width: 48, height: 48)
                        .background(Lab.surface, in: Circle())
                }
                .accessibilityIdentifier("lesson.repeatVoice")
            }
            Button {
                if listening { stop() } else { speak() }
            } label: {
                Label(listening ? (english ? "Mute" : "Silenciar") : (english ? "Listen" : "Oír"),
                      systemImage: listening ? "speaker.slash" : "speaker.wave.2")
                    .padding(.horizontal, 14)
                    .frame(minHeight: 48)
                    .background(Lab.surface, in: Capsule())
            }
            .accessibilityIdentifier("lesson.voice")
        }
        .font(Lab.font("control"))
        .buttonStyle(.plain)
        .hoverEffect(.highlight)
    }

    private func speak() {
        guard scenePhase == .active, enabled else { return }
        guard let voice = AVSpeechSynthesisVoice(language: english ? "en-US" : "es-ES") else {
            unavailable = true
            stop()
            return
        }
        unavailable = false
        let synth = reader ?? AVSpeechSynthesizer()
        reader = synth
        synth.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: script)
        utterance.voice = voice
        utterance.rate = 0.43
        listening = true
        synth.speak(utterance)
    }

    private func stop() {
        listening = false
        reader?.stopSpeaking(at: .immediate)
    }
}

struct LessonOption: Identifiable {
    let id: String
    let title: String
    let symbol: String
}

struct ChoiceGroup: View {
    let options: [LessonOption]
    let selection: String?
    let onSelect: (String) -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { choices(compact: true) }
            VStack(spacing: 12) { choices(compact: false) }
        }
        .buttonStyle(.plain)
    }

    private func choices(compact: Bool) -> some View {
        ForEach(options) { option in
            let selected = selection == option.id
            Button { onSelect(option.id) } label: {
                let layout = compact ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(spacing: 8))
                layout {
                    HStack(spacing: 8) {
                        Image(systemName: option.symbol).font(.title2)
                        if compact {
                            Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                                .foregroundStyle(selected ? Lab.action : Lab.controlEdge)
                        }
                    }
                    .accessibilityHidden(true)
                    Text(option.title)
                        .font(Lab.font("control"))
                        .fixedSize(horizontal: compact, vertical: true)
                    if !compact {
                        Spacer(minLength: 0)
                        Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                            .foregroundStyle(selected ? Lab.action : Lab.controlEdge)
                            .accessibilityHidden(true)
                    }
                }
                .foregroundStyle(selected ? Lab.action : Lab.label)
                .padding(14)
                .frame(maxWidth: .infinity, minHeight: 78)
                .background(selected ? Lab.selection : Lab.surface, in: .rect(cornerRadius: 20))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(selected ? Lab.action : Lab.controlEdge, lineWidth: selected ? 2.5 : 1.5)
                }
                .contentShape(.rect(cornerRadius: 20))
            }
            .accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityIdentifier("lesson.option." + option.id)
            .hoverEffect(.highlight)
        }
    }
}
