import SwiftUI

// MARK: - Egitim (coach marks) kaplama gorunumu
// Girisin ardindan bir kez gosterilen, ekranin belirli bolgelerini spotlight
// deliklerle vurgulayan ve yonlendirici baloncuklar sunan rehberli tur.

struct TutorialStep: Identifiable, Equatable {
    let id: Int
    let title: String
    let message: String
    let targetFrame: CGRect
    let tooltipEdge: Edge
    let targetCornerRadius: CGFloat

    init(
        id: Int,
        title: String,
        message: String,
        targetFrame: CGRect,
        tooltipEdge: Edge = .top,
        targetCornerRadius: CGFloat = 18
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.targetFrame = targetFrame
        self.tooltipEdge = tooltipEdge
        self.targetCornerRadius = targetCornerRadius
    }
}

// MARK: - Kaplama

struct TutorialOverlayView: View {

    let steps: [TutorialStep]
    var onFinish: () -> Void

    @State private var currentIndex: Int = 0
    @State private var isTooltipVisible: Bool = false

    private var currentStep: TutorialStep { steps[currentIndex] }
    private let tooltipHorizontalPadding: CGFloat = 20
    private let spotlightPadding: CGFloat = 10

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                spotlightBackground(screen: proxy.size)
                    .animation(Theme.Motion.standard, value: currentIndex)
                    .allowsHitTesting(true)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        // Ekranin bos yerine dokunma ileri gecirir
                        advance()
                    }

                // Hedef cevresine atan parlama halkasi
                RoundedRectangle(cornerRadius: currentStep.targetCornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.gmPurple, .gmCyan, .gmPink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: Theme.Stroke.thick
                    )
                    .frame(
                        width: currentStep.targetFrame.width + spotlightPadding * 2,
                        height: currentStep.targetFrame.height + spotlightPadding * 2
                    )
                    .position(
                        x: currentStep.targetFrame.midX,
                        y: currentStep.targetFrame.midY
                    )
                    .shadow(color: .gmPurple.opacity(0.7), radius: 12)
                    .allowsHitTesting(false)
                    .animation(Theme.Motion.standard, value: currentIndex)

                // Baloncuk
                tooltipBubble(screen: proxy.size)
                    .opacity(isTooltipVisible ? 1 : 0)
                    .offset(y: isTooltipVisible ? 0 : 10)
                    .animation(.easeOut(duration: 0.35).delay(0.15), value: currentIndex)
                    .animation(.easeOut(duration: 0.35).delay(0.15), value: isTooltipVisible)
            }
            .onAppear {
                withAnimation { isTooltipVisible = true }
            }
        }
        .ignoresSafeArea()
        .transition(.opacity)
    }

    // MARK: - Spotlight arka plan (karartilmis + delikli)

    private func spotlightBackground(screen: CGSize) -> some View {
        let frame = currentStep.targetFrame.insetBy(
            dx: -spotlightPadding,
            dy: -spotlightPadding
        )
        return Rectangle()
            .fill(Color.black.opacity(0.78))
            .mask(
                Rectangle()
                    .overlay(
                        RoundedRectangle(cornerRadius: currentStep.targetCornerRadius, style: .continuous)
                            .frame(width: frame.width, height: frame.height)
                            .position(x: frame.midX, y: frame.midY)
                            .blendMode(.destinationOut)
                    )
                    .compositingGroup()
            )
    }

    // MARK: - Baloncuk

    private func tooltipBubble(screen: CGSize) -> some View {
        let bubbleMaxWidth = screen.width - tooltipHorizontalPadding * 2
        let target = currentStep.targetFrame
        let spacing: CGFloat = 28

        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            // Ilerleme noktalari
            HStack(spacing: 6) {
                ForEach(steps.indices, id: \.self) { idx in
                    Capsule()
                        .fill(idx == currentIndex ? Color.gmPurple : Color.gmBorder)
                        .frame(width: idx == currentIndex ? 20 : 6, height: 6)
                        .animation(Theme.Motion.snappy, value: currentIndex)
                }
            }

            Text(currentStep.title)
                .font(GMFont.titleSmall)
                .foregroundColor(.gmTextPrimary)

            Text(currentStep.message)
                .font(GMFont.bodyMedium)
                .foregroundColor(.gmTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)

            HStack(spacing: Theme.Spacing.sm) {
                Button {
                    HapticManager.light()
                    onFinish()
                } label: {
                    Text("tutorial.skip")
                        .font(GMFont.labelSmall)
                        .foregroundColor(.gmTextTertiary)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.xs)
                }

                Spacer()

                Button {
                    advance()
                } label: {
                    HStack(spacing: 6) {
                        Text(currentIndex == steps.count - 1 ? "tutorial.done" : "tutorial.next")
                            .font(GMFont.labelMedium)
                        Image(systemName: currentIndex == steps.count - 1
                              ? "checkmark.circle.fill"
                              : "arrow.right.circle.fill")
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(
                        Capsule().fill(
                            LinearGradient(
                                colors: [.gmPurple, .gmPink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    )
                }
            }
            .padding(.top, 4)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: bubbleMaxWidth, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                .fill(Color.gmCardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [.gmPurple.opacity(0.5), .gmCyan.opacity(0.5)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: Theme.Stroke.thin
                        )
                )
        )
        .shadow(color: .black.opacity(0.4), radius: 16, y: 8)
        .overlay(alignment: tooltipArrowAlignment) {
            tooltipArrow
                .offset(tooltipArrowOffset)
        }
        .position(bubblePosition(screen: screen, targetFrame: target, spacing: spacing))
    }

    // MARK: - Yardimci: baloncuk konumlandirma

    private func bubblePosition(screen: CGSize, targetFrame: CGRect, spacing: CGFloat) -> CGPoint {
        let approximateBubbleHeight: CGFloat = 150
        let approximateBubbleWidth: CGFloat = screen.width - tooltipHorizontalPadding * 2
        let halfHeight = approximateBubbleHeight / 2
        let halfWidth = approximateBubbleWidth / 2

        switch currentStep.tooltipEdge {
        case .top:
            let y = targetFrame.minY - spacing - halfHeight
            let clampedY = max(halfHeight + 40, y)
            return CGPoint(x: screen.width / 2, y: clampedY)
        case .bottom:
            let y = targetFrame.maxY + spacing + halfHeight
            let clampedY = min(screen.height - halfHeight - 60, y)
            return CGPoint(x: screen.width / 2, y: clampedY)
        case .leading:
            return CGPoint(x: halfWidth + tooltipHorizontalPadding, y: targetFrame.midY)
        case .trailing:
            return CGPoint(x: screen.width - halfWidth - tooltipHorizontalPadding, y: targetFrame.midY)
        }
    }

    private var tooltipArrowAlignment: Alignment {
        switch currentStep.tooltipEdge {
        case .top: return .bottom
        case .bottom: return .top
        case .leading: return .trailing
        case .trailing: return .leading
        }
    }

    private var tooltipArrowOffset: CGSize {
        switch currentStep.tooltipEdge {
        case .top: return CGSize(width: 0, height: 8)
        case .bottom: return CGSize(width: 0, height: -8)
        case .leading: return CGSize(width: 8, height: 0)
        case .trailing: return CGSize(width: -8, height: 0)
        }
    }

    private var tooltipArrow: some View {
        Triangle()
            .fill(Color.gmCardBg)
            .frame(width: 16, height: 10)
            .rotationEffect(arrowRotation)
    }

    private var arrowRotation: Angle {
        switch currentStep.tooltipEdge {
        case .top: return .degrees(180)
        case .bottom: return .degrees(0)
        case .leading: return .degrees(90)
        case .trailing: return .degrees(-90)
        }
    }

    // MARK: - Adim ilerletme

    private func advance() {
        HapticManager.light()
        if currentIndex < steps.count - 1 {
            withAnimation(Theme.Motion.standard) {
                currentIndex += 1
            }
        } else {
            onFinish()
        }
    }
}

// MARK: - Ucgen sekli (baloncuk oku icin)

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
