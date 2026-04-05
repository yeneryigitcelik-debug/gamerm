import SwiftUI

// MARK: - Filtre Gorunumu
// Kesfet ekraninda gosterilecek profilleri filtrelemek icin kullanilan alt sayfa.
// Yas, mesafe, cinsiyet, platform, tur, seviye, zaman dilimi ve dogrulama filtrelerini icerir.

struct FiltersView: View {

    // MARK: - Ozellikler

    @Environment(\.dismiss) private var dismiss

    /// Mevcut tercihler (duzenlenmek uzere kopyalanir)
    @State private var ageMin: Double
    @State private var ageMax: Double
    @State private var maxDistance: Double
    @State private var selectedGenders: Set<Gender>
    @State private var selectedPlatforms: Set<GamingPlatform>
    @State private var selectedGenres: Set<GameGenre>
    @State private var selectedSkillLevels: Set<SkillLevel>
    @State private var selectedTimeSlot: TimeSlot?
    @State private var showOnlyVerified: Bool
    @State private var showOnlyOnline: Bool

    /// Filtre uygulama callback'i
    let onApply: (MatchPreferences) -> Void

    // MARK: - Baslatma

    init(
        preferences: MatchPreferences,
        onApply: @escaping (MatchPreferences) -> Void
    ) {
        self.onApply = onApply
        _ageMin = State(initialValue: Double(preferences.ageRange.min))
        _ageMax = State(initialValue: Double(preferences.ageRange.max))
        _maxDistance = State(initialValue: Double(preferences.maxDistance))
        _selectedGenders = State(initialValue: Set(preferences.preferredGenders))
        _selectedPlatforms = State(initialValue: Set(preferences.preferredPlatforms))
        _selectedGenres = State(initialValue: Set(preferences.preferredGenres))
        _selectedSkillLevels = State(initialValue: Set(preferences.preferredSkillLevel))
        _selectedTimeSlot = State(initialValue: preferences.preferredPlaySchedule)
        _showOnlyVerified = State(initialValue: preferences.showOnlyVerified)
        _showOnlyOnline = State(initialValue: preferences.showOnlyOnline)
    }

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Yas araligi
                    ageRangeSection

                    // Mesafe
                    distanceSection

                    // Cinsiyet
                    genderSection

                    // Platform
                    platformSection

                    // Oyun turu
                    genreSection

                    // Yetenek seviyesi
                    skillLevelSection

                    // Oyun zamani
                    timeSlotSection

                    // Togglelar
                    togglesSection

                    // Alt butonlar
                    bottomButtons
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }
            .background(Color.gmDarkBg)
            .navigationTitle(String(localized: "filters.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.gmTextSecondary)
                    }
                }
            }
            .toolbarBackground(Color.gmDarkBg, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Yas Araligi

    private var ageRangeSection: some View {
        FilterSectionView(title: String(localized: "filters.ageRange"), icon: "person.2.fill") {
            VStack(spacing: 12) {
                // Yas gostergesi
                HStack {
                    Text("\(Int(ageMin))")
                        .font(.title3.weight(.bold))
                        .foregroundColor(.gmPurple)

                    Spacer()

                    Text("-")
                        .foregroundColor(.gmTextTertiary)

                    Spacer()

                    Text("\(Int(ageMax))")
                        .font(.title3.weight(.bold))
                        .foregroundColor(.gmPurple)
                }

                // Minimum yas slider
                VStack(alignment: .leading, spacing: 4) {
                    Text("filters.ageMin")
                        .font(.caption)
                        .foregroundColor(.gmTextTertiary)

                    Slider(
                        value: $ageMin,
                        in: Double(AgeRange.absoluteMin)...ageMax,
                        step: 1
                    )
                    .tint(.gmPurple)
                    .onChange(of: ageMin) { _, newValue in
                        if newValue > ageMax {
                            ageMin = ageMax
                        }
                        HapticManager.selection()
                    }
                }

                // Maksimum yas slider
                VStack(alignment: .leading, spacing: 4) {
                    Text("filters.ageMax")
                        .font(.caption)
                        .foregroundColor(.gmTextTertiary)

                    Slider(
                        value: $ageMax,
                        in: ageMin...Double(AgeRange.absoluteMax),
                        step: 1
                    )
                    .tint(.gmPink)
                    .onChange(of: ageMax) { _, newValue in
                        if newValue < ageMin {
                            ageMax = ageMin
                        }
                        HapticManager.selection()
                    }
                }
            }
        }
    }

    // MARK: - Mesafe

    private var distanceSection: some View {
        FilterSectionView(title: String(localized: "filters.maxDistance"), icon: "location.fill") {
            VStack(spacing: 8) {
                HStack {
                    Text(String(format: String(localized: "filters.distance.value"), Int(maxDistance)))
                        .font(.title3.weight(.bold))
                        .foregroundColor(.gmCyan)

                    Spacer()

                    if maxDistance >= 200 {
                        Text("filters.distance.unlimited")
                            .font(.caption)
                            .foregroundColor(.gmTextTertiary)
                    }
                }

                Slider(
                    value: $maxDistance,
                    in: 1...200,
                    step: 1
                )
                .tint(.gmCyan)
                .onChange(of: maxDistance) { _, _ in
                    HapticManager.selection()
                }

                HStack {
                    Text(String(format: String(localized: "filters.distance.value"), 1))
                        .font(.caption2)
                        .foregroundColor(.gmTextTertiary)
                    Spacer()
                    Text(String(format: String(localized: "filters.distance.value"), 200))
                        .font(.caption2)
                        .foregroundColor(.gmTextTertiary)
                }
            }
        }
    }

    // MARK: - Cinsiyet

    private var genderSection: some View {
        FilterSectionView(title: String(localized: "filters.genderPreference"), icon: "person.fill.questionmark") {
            FlowLayout(spacing: 8) {
                ForEach(Gender.allCases, id: \.self) { gender in
                    FilterChip(
                        title: gender.displayName,
                        icon: gender.iconName,
                        isSelected: selectedGenders.contains(gender),
                        color: .gmPurple
                    ) {
                        toggleSelection(&selectedGenders, item: gender)
                    }
                }
            }
        }
    }

    // MARK: - Platform

    private var platformSection: some View {
        FilterSectionView(title: String(localized: "filters.platforms"), icon: "gamecontroller.fill") {
            FlowLayout(spacing: 8) {
                ForEach(GamingPlatform.allCases, id: \.self) { platform in
                    FilterChip(
                        title: platform.displayName,
                        icon: platform.iconName,
                        isSelected: selectedPlatforms.contains(platform),
                        color: .gmCyan
                    ) {
                        toggleSelection(&selectedPlatforms, item: platform)
                    }
                }
            }
        }
    }

    // MARK: - Oyun Turu

    private var genreSection: some View {
        FilterSectionView(title: String(localized: "filters.gameGenre"), icon: "square.grid.2x2.fill") {
            FlowLayout(spacing: 8) {
                ForEach(GameGenre.allCases, id: \.self) { genre in
                    FilterChip(
                        title: genre.displayName,
                        icon: genre.iconName,
                        isSelected: selectedGenres.contains(genre),
                        color: .gmOrange
                    ) {
                        toggleSelection(&selectedGenres, item: genre)
                    }
                }
            }
        }
    }

    // MARK: - Yetenek Seviyesi

    private var skillLevelSection: some View {
        FilterSectionView(title: String(localized: "filters.skillLevel"), icon: "chart.bar.fill") {
            FlowLayout(spacing: 8) {
                ForEach(SkillLevel.allCases, id: \.self) { level in
                    FilterChip(
                        title: level.displayName,
                        icon: level.iconName,
                        isSelected: selectedSkillLevels.contains(level),
                        color: .gmGreen
                    ) {
                        toggleSelection(&selectedSkillLevels, item: level)
                    }
                }
            }
        }
    }

    // MARK: - Oyun Zamani

    private var timeSlotSection: some View {
        FilterSectionView(title: String(localized: "filters.playTime"), icon: "clock.fill") {
            FlowLayout(spacing: 8) {
                ForEach(TimeSlot.allCases, id: \.self) { slot in
                    FilterChip(
                        title: slot.displayName,
                        icon: slot.iconName,
                        isSelected: selectedTimeSlot == slot,
                        color: .gmPink
                    ) {
                        HapticManager.selection()
                        if selectedTimeSlot == slot {
                            selectedTimeSlot = nil
                        } else {
                            selectedTimeSlot = slot
                        }
                    }
                }
            }
        }
    }

    // MARK: - Togglelar

    private var togglesSection: some View {
        VStack(spacing: 0) {
            FilterToggleRow(
                title: String(localized: "filters.verifiedOnly"),
                icon: "checkmark.seal.fill",
                iconColor: .gmCyan,
                isOn: $showOnlyVerified
            )

            Divider()
                .overlay(Color.gmBorder)

            FilterToggleRow(
                title: String(localized: "filters.onlineOnly"),
                icon: "circle.fill",
                iconColor: .green,
                isOn: $showOnlyOnline
            )
        }
        .background(Color.gmCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.gmBorder, lineWidth: 1)
        )
    }

    // MARK: - Alt butonlar

    private var bottomButtons: some View {
        HStack(spacing: 12) {
            // Sifirla
            Button {
                resetFilters()
                HapticManager.medium()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("filters.reset")
                }
                .font(.body.weight(.semibold))
                .foregroundColor(.gmTextSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color.gmSurface)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.gmBorder, lineWidth: 1)
                )
            }

            // Uygula
            Button {
                applyFilters()
                HapticManager.success()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark")
                    Text("common.apply")
                }
                .font(.body.weight(.bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: .gmPurple.opacity(0.4), radius: 8)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    // MARK: - Yardimci metodlar

    private func toggleSelection<T: Hashable>(
        _ set: inout Set<T>,
        item: T
    ) {
        HapticManager.selection()
        if set.contains(item) {
            set.remove(item)
        } else {
            set.insert(item)
        }
    }

    private func resetFilters() {
        let defaults = MatchPreferences.default
        ageMin = Double(defaults.ageRange.min)
        ageMax = Double(defaults.ageRange.max)
        maxDistance = Double(defaults.maxDistance)
        selectedGenders = Set(defaults.preferredGenders)
        selectedPlatforms = Set(defaults.preferredPlatforms)
        selectedGenres = Set(defaults.preferredGenres)
        selectedSkillLevels = Set(defaults.preferredSkillLevel)
        selectedTimeSlot = defaults.preferredPlaySchedule
        showOnlyVerified = defaults.showOnlyVerified
        showOnlyOnline = defaults.showOnlyOnline
    }

    private func applyFilters() {
        let preferences = MatchPreferences(
            ageRange: AgeRange(min: Int(ageMin), max: Int(ageMax)),
            maxDistance: Int(maxDistance),
            preferredGenders: Array(selectedGenders),
            preferredPlatforms: Array(selectedPlatforms),
            preferredGenres: Array(selectedGenres),
            preferredSkillLevel: Array(selectedSkillLevels),
            mustPlayGames: [],
            preferredPlaySchedule: selectedTimeSlot,
            showOnlyVerified: showOnlyVerified,
            showOnlyOnline: showOnlyOnline
        )
        onApply(preferences)
        dismiss()
    }
}

// MARK: - Filtre bolum baslik gorunumu

struct FilterSectionView<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundColor(.gmPurple)

                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundColor(.white)
            }

            content()
        }
        .padding(16)
        .background(Color.gmCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.gmBorder, lineWidth: 1)
        )
    }
}

// MARK: - Filtre chip gorunumu

struct FilterChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11))

                Text(title)
                    .font(.caption.weight(.medium))
                    .lineLimit(1)
            }
            .foregroundColor(isSelected ? .white : .gmTextSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                isSelected
                    ? AnyShapeStyle(color.opacity(0.3))
                    : AnyShapeStyle(Color.gmSurface)
            )
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(
                        isSelected ? color : Color.gmBorder,
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Toggle satiri

struct FilterToggleRow: View {
    let title: String
    let icon: String
    let iconColor: Color
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundColor(iconColor)

                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
            }
        }
        .tint(.gmPurple)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .onChange(of: isOn) { _, _ in
            HapticManager.selection()
        }
    }
}

// MARK: - Onizleme

#Preview("FiltersView") {
    FiltersView(
        preferences: .default
    ) { updatedPreferences in
        print("Filtreler uygulandi: \(updatedPreferences)")
    }
}

#Preview("FiltersView - Ozel Tercihler") {
    FiltersView(
        preferences: MatchPreferences.preview
    ) { updatedPreferences in
        print("Filtreler uygulandi: \(updatedPreferences)")
    }
}
