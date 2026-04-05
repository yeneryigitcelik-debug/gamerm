import SwiftUI

// MARK: - Tipografi hiyerarsisi
// Uygulama genelinde tutarli font kullanimini saglayan merkezi yazi tipi paleti.

enum GMFont {

    // MARK: - Display / Baslik

    static var displayLarge: Font { .system(size: 36, weight: .black, design: .rounded) }
    static var displayMedium: Font { .system(size: 28, weight: .bold, design: .rounded) }
    static var displaySmall: Font { .system(size: 22, weight: .bold, design: .rounded) }

    // MARK: - Title

    static var titleLarge: Font { .title.weight(.bold) }
    static var titleMedium: Font { .title2.weight(.bold) }
    static var titleSmall: Font { .title3.weight(.semibold) }

    // MARK: - Govde

    static var bodyLarge: Font { .body }
    static var bodyMedium: Font { .subheadline }
    static var bodySmall: Font { .footnote }

    // MARK: - Etiket

    static var labelLarge: Font { .body.weight(.semibold) }
    static var labelMedium: Font { .subheadline.weight(.semibold) }
    static var labelSmall: Font { .caption.weight(.semibold) }

    // MARK: - Monospace (kodlar, ID'ler)

    static var mono: Font { .system(.body, design: .monospaced) }
}
