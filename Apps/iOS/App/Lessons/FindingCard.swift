import SwiftUI

struct FindingCard: View {
    let lesson: LessonID
    let evidence: LessonEvidence
    let english: Bool
    let height: CGFloat
    var sharing = false
    @State private var reference = false
    @State private var covered = false
    @State private var otherQuarter = false
    @State private var above = false

    private var compare: String {
        if covered { return english ? "Switch position" : "Cambiar de posición" }
        return switch lesson {
        case .rings: reference ? (english ? "Recover the rings" : "Recuperar los anillos") :
                               (english ? "See edge-on" : "Ver de canto")
        case .home: english ? "Compare the two noons" : "Comparar los dos mediodías"
        case .moon: reference ? (english ? "Back to the quarter" : "Volver al cuarto") :
                              (english ? "Compare with full Moon" : "Comparar con la luna llena")
        }
    }

    var body: some View {
        let words = lesson.words(english)
        let position = above ? 0 : reference ? evidence.reference : otherQuarter ? 4 - evidence.result : evidence.result
        let label = covered ? (english ? "Covered" : "Tapada") : lesson.label(position, english: english)
        VStack(spacing: 16) {
            ExperimentCanvas(label: label, caption: words.caption, reset: nil, english: english) {
                LessonModel(lesson: lesson, position: position, covered: covered, english: english)
            }
            .frame(height: height)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { actions }
                VStack(spacing: 12) { actions }
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var actions: some View {
        Button {
            above = false
            reference.toggle()
        } label: {
            Label(compare,
                  systemImage: "arrow.left.arrow.right")
        }
        .buttonStyle(LabButtonStyle())
        .accessibilityIdentifier(sharing ? "lesson.compare" : "lesson.evidence")
        if lesson == .rings {
            Button(above ? (english ? "From below" : "Desde abajo") : (english ? "From above" : "Desde arriba")) {
                reference = false
                above.toggle()
            }
            .buttonStyle(LabButtonStyle())
            .accessibilityIdentifier("lesson.above")
        }
        if lesson == .moon && sharing {
            Button(covered ? (english ? "Uncover" : "Destapar") : (english ? "Cover" : "Tapar")) {
                covered.toggle()
            }
            .buttonStyle(LabButtonStyle())
            .accessibilityIdentifier("lesson.cover")
            Button(covered ? (english ? "Try the other side" : "Probar el otro lado") : (english ? "Other quarter" : "Otro cuarto")) {
                reference = false
                otherQuarter.toggle()
            }
            .buttonStyle(LabButtonStyle())
            .accessibilityIdentifier("lesson.other")
        }
    }
}

struct ShowFinding: View {
    let lesson: LessonID
    let evidence: LessonEvidence
    let english: Bool
    let onReturn: () -> Void

    var body: some View {
        let words = lesson.words(english)
        GeometryReader { proxy in
            VStack(spacing: 0) {
                Button(action: onReturn) {
                    Label(english ? "Finding" : "Hallazgo", systemImage: "arrow.left")
                }
                .buttonStyle(LabButtonStyle())
                .keyboardShortcut(.cancelAction)
                .accessibilityIdentifier("lesson.return")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                ScrollView {
                    VStack(spacing: 20) {
                        Text(words.show).font(Lab.font("section"))
                        FindingCard(lesson: lesson, evidence: evidence, english: english,
                                    height: max(330, min(proxy.size.height - 288, 610)), sharing: true)
                    }
                    .padding(24)
                    .frame(maxWidth: 980)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .foregroundStyle(Lab.label)
        .background(Lab.canvas.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}
