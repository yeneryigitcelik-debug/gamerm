import SwiftUI

// MARK: - Egitim sunumu - MainTabView uzerine oturan saydam katman
// Ana sekmelerin yaklasik konumlarini hesaplayip TutorialOverlayView'e besler.

struct TutorialHostView: View {

    var onFinish: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let steps = buildSteps(screen: proxy.size, insets: proxy.safeAreaInsets)
            TutorialOverlayView(steps: steps, onFinish: onFinish)
        }
    }

    // MARK: - Adim kurulumu

    private func buildSteps(screen: CGSize, insets: EdgeInsets) -> [TutorialStep] {
        // Ust "Kesfet" swipe kart yiginini yaklasik ortala.
        let cardWidth = screen.width - 40
        let cardHeight = min(screen.height * 0.56, 520)
        let cardTop = insets.top + 60
        let cardFrame = CGRect(
            x: (screen.width - cardWidth) / 2,
            y: cardTop,
            width: cardWidth,
            height: cardHeight
        )

        // Filtre butonu (sag ust)
        let filterFrame = CGRect(
            x: screen.width - 64,
            y: insets.top + 8,
            width: 44,
            height: 44
        )

        // Tab bar ikonlari (altta, 5 sekme)
        let tabCount: CGFloat = 5
        let tabWidth = screen.width / tabCount
        let tabBarTop = screen.height - insets.bottom - 50
        let tabIconHeight: CGFloat = 46

        func tabFrame(index: Int) -> CGRect {
            CGRect(
                x: tabWidth * CGFloat(index),
                y: tabBarTop,
                width: tabWidth,
                height: tabIconHeight
            )
        }

        // index: discover=0, matches=1, lfg=2, chat=3, profile=4
        return [
            TutorialStep(
                id: 0,
                title: String(localized: "tutorial.discover.title"),
                message: String(localized: "tutorial.discover.message"),
                targetFrame: cardFrame,
                tooltipEdge: .bottom,
                targetCornerRadius: 24
            ),
            TutorialStep(
                id: 1,
                title: String(localized: "tutorial.filters.title"),
                message: String(localized: "tutorial.filters.message"),
                targetFrame: filterFrame,
                tooltipEdge: .bottom,
                targetCornerRadius: 12
            ),
            TutorialStep(
                id: 2,
                title: String(localized: "tutorial.chat.title"),
                message: String(localized: "tutorial.chat.message"),
                targetFrame: tabFrame(index: 3),
                tooltipEdge: .top,
                targetCornerRadius: 12
            ),
            TutorialStep(
                id: 3,
                title: String(localized: "tutorial.social.title"),
                message: String(localized: "tutorial.social.message"),
                targetFrame: tabFrame(index: 2),
                tooltipEdge: .top,
                targetCornerRadius: 12
            ),
            TutorialStep(
                id: 4,
                title: String(localized: "tutorial.profile.title"),
                message: String(localized: "tutorial.profile.message"),
                targetFrame: tabFrame(index: 4),
                tooltipEdge: .top,
                targetCornerRadius: 12
            )
        ]
    }
}
