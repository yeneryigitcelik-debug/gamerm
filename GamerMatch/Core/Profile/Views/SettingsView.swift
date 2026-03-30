import SwiftUI

// MARK: - Ayarlar ekrani
// Hesap, eslesme tercihleri, bildirimler, gizlilik, premium, destek ve hesap islemleri
// bolumleri iceren tam donanimli ayarlar sayfasi. Koyu oyun temasi.

struct SettingsView: View {

    // MARK: - Durum yonetimi

    @ObservedObject var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss

    // MARK: - Yerel durumlar

    // Bildirim tercihleri
    @State private var matchNotifications = true
    @State private var messageNotifications = true
    @State private var gameInviteNotifications = true
    @State private var lfgNotifications = true

    // Gizlilik tercihleri
    @State private var hideProfile = false
    @State private var shareLocation = true
    @State private var showOnlineStatus = true

    // Alert durumlari
    @State private var showSignOutAlert = false
    @State private var showDeleteAccountAlert = false
    @State private var showDeleteConfirmation = false

    // Eslesme tercihleri
    @State private var ageRangeMin: Double = 18
    @State private var ageRangeMax: Double = 35
    @State private var maxDistance: Double = 50
    @State private var selectedGenders: Set<Gender> = Set(Gender.allCases)

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        accountSection
                        matchPreferencesSection
                        notificationSection
                        privacySection
                        premiumSection
                        supportSection
                        accountActionsSection
                        versionInfo
                        Spacer(minLength: 32)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarItems }
            .alert("Cikis Yap", isPresented: $showSignOutAlert) {
                Button("Cikis Yap", role: .destructive) {
                    viewModel.signOut()
                    dismiss()
                }
                Button("Iptal", role: .cancel) {}
            } message: {
                Text("Hesabinizdan cikis yapmak istediginize emin misiniz?")
            }
            .alert("Hesabi Sil", isPresented: $showDeleteAccountAlert) {
                Button("Devam Et", role: .destructive) {
                    showDeleteConfirmation = true
                }
                Button("Iptal", role: .cancel) {}
            } message: {
                Text("Hesabiniz ve tum verileriniz kalici olarak silinecek. Bu islem geri alinamaz.")
            }
            .alert("Emin misiniz?", isPresented: $showDeleteConfirmation) {
                Button("Hesabi Kalici Olarak Sil", role: .destructive) {
                    Task { await viewModel.deleteAccount() }
                    dismiss()
                }
                Button("Iptal", role: .cancel) {}
            } message: {
                Text("Bu islem geri alinamaz. Tum verileriniz, eslesmeleriniz ve mesajlariniz silinecektir.")
            }
            .onAppear { loadPreferences() }
        }
    }

    // MARK: - Hesap bolumu

    @ViewBuilder
    private var accountSection: some View {
        settingsSection(title: "Hesap", icon: "person.circle.fill") {
            settingsRow(
                icon: "envelope.fill",
                title: "E-posta",
                subtitle: maskedEmail,
                color: .gmPurple
            )

            settingsRow(
                icon: "lock.fill",
                title: "Sifre Degistir",
                color: .gmPurple,
                hasChevron: true
            )

            settingsRow(
                icon: "phone.fill",
                title: "Telefon Numarasi",
                subtitle: "Eklenmedi",
                color: .gmPurple,
                hasChevron: true
            )

            settingsRow(
                icon: "checkmark.seal.fill",
                title: "Hesap Dogrulama",
                subtitle: (viewModel.user?.isVerified ?? false) ? "Dogrulanmis" : "Dogrulanmamis",
                color: (viewModel.user?.isVerified ?? false) ? .gmGreen : .gmOrange,
                hasChevron: true
            )
        }
    }

    // MARK: - Eslesme tercihleri bolumu

    @ViewBuilder
    private var matchPreferencesSection: some View {
        settingsSection(title: "Eslesme Tercihleri", icon: "heart.circle.fill") {

            // Yas araligi
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("Yas Araligi", systemImage: "calendar")
                        .font(.subheadline)
                        .foregroundColor(.gmTextPrimary)
                    Spacer()
                    Text("\(Int(ageRangeMin))-\(Int(ageRangeMax))")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.gmPurple)
                }

                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Min: \(Int(ageRangeMin))")
                            .font(.caption2)
                            .foregroundColor(.gmTextTertiary)
                        Slider(
                            value: $ageRangeMin,
                            in: Double(AgeRange.absoluteMin)...ageRangeMax,
                            step: 1
                        )
                        .tint(.gmPurple)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Max: \(Int(ageRangeMax))")
                            .font(.caption2)
                            .foregroundColor(.gmTextTertiary)
                        Slider(
                            value: $ageRangeMax,
                            in: ageRangeMin...Double(AgeRange.absoluteMax),
                            step: 1
                        )
                        .tint(.gmPink)
                    }
                }
            }
            .padding(.vertical, 4)

            Divider().background(Color.gmBorder)

            // Mesafe
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("Maksimum Mesafe", systemImage: "location.circle")
                        .font(.subheadline)
                        .foregroundColor(.gmTextPrimary)
                    Spacer()
                    Text("\(Int(maxDistance)) km")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.gmPurple)
                }

                Slider(value: $maxDistance, in: 5...500, step: 5)
                    .tint(.gmCyan)
            }
            .padding(.vertical, 4)

            Divider().background(Color.gmBorder)

            // Cinsiyet tercihi
            VStack(alignment: .leading, spacing: 8) {
                Label("Cinsiyet Tercihi", systemImage: "person.2")
                    .font(.subheadline)
                    .foregroundColor(.gmTextPrimary)

                HStack(spacing: 8) {
                    ForEach(Gender.allCases, id: \.self) { gender in
                        genderPreferencePill(gender: gender)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    /// Cinsiyet tercih kapsulu
    @ViewBuilder
    private func genderPreferencePill(gender: Gender) -> some View {
        let isSelected = selectedGenders.contains(gender)
        Button {
            if isSelected {
                // En az bir secim olmali
                if selectedGenders.count > 1 {
                    selectedGenders.remove(gender)
                }
            } else {
                selectedGenders.insert(gender)
            }
            HapticManager.selection()
        } label: {
            Text(gender.displayName)
                .font(.caption.weight(.semibold))
                .foregroundColor(isSelected ? .white : .gmTextSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.gmPurple.opacity(0.3) : Color.gmSurface)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(
                            isSelected ? Color.gmPurple : Color.gmBorder,
                            lineWidth: 1
                        )
                )
        }
    }

    // MARK: - Bildirim bolumu

    @ViewBuilder
    private var notificationSection: some View {
        settingsSection(title: "Bildirimler", icon: "bell.circle.fill") {
            settingsToggle(
                icon: "heart.fill",
                title: "Eslesme Bildirimleri",
                subtitle: "Yeni eslesmelerden haberdar ol",
                color: .gmPink,
                isOn: $matchNotifications
            )

            settingsToggle(
                icon: "bubble.fill",
                title: "Mesaj Bildirimleri",
                subtitle: "Yeni mesajlardan haberdar ol",
                color: .gmCyan,
                isOn: $messageNotifications
            )

            settingsToggle(
                icon: "gamecontroller.fill",
                title: "Oyun Davetleri",
                subtitle: "Oyun davetlerinden haberdar ol",
                color: .gmPurple,
                isOn: $gameInviteNotifications
            )

            settingsToggle(
                icon: "person.3.fill",
                title: "LFG Bildirimleri",
                subtitle: "Grup aramalari icin bildirim al",
                color: .gmGreen,
                isOn: $lfgNotifications
            )
        }
    }

    // MARK: - Gizlilik bolumu

    @ViewBuilder
    private var privacySection: some View {
        settingsSection(title: "Gizlilik", icon: "lock.circle.fill") {
            settingsToggle(
                icon: "eye.slash.fill",
                title: "Profili Gizle",
                subtitle: "Profilin eslesme kartlarinda gorunmez",
                color: .gmOrange,
                isOn: $hideProfile
            )

            settingsToggle(
                icon: "location.fill",
                title: "Konum Paylasimi",
                subtitle: "Yaklasik konumunu paylas",
                color: .gmCyan,
                isOn: $shareLocation
            )

            settingsToggle(
                icon: "circle.fill",
                title: "Cevrimici Durumu",
                subtitle: "Diger kullanicilar aktif oldugunu gorsun",
                color: .gmGreen,
                isOn: $showOnlineStatus
            )
        }
    }

    // MARK: - Premium bolumu

    @ViewBuilder
    private var premiumSection: some View {
        settingsSection(title: "Premium", icon: "crown.fill") {
            VStack(spacing: 12) {
                // Mevcut plan durumu
                HStack(spacing: 12) {
                    Image(systemName: "crown.fill")
                        .font(.title2)
                        .foregroundColor(
                            (viewModel.user?.isPremium ?? false)
                                ? .gmYellow : .gmTextTertiary
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(
                            (viewModel.user?.isPremium ?? false)
                                ? "Premium Uye" : "Ucretsiz Plan"
                        )
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.gmTextPrimary)

                        Text(
                            (viewModel.user?.isPremium ?? false)
                                ? "Tum ozellikler aktif"
                                : "Sinirli ozellikler"
                        )
                        .font(.caption)
                        .foregroundColor(.gmTextTertiary)
                    }

                    Spacer()
                }

                if !(viewModel.user?.isPremium ?? false) {
                    // Yukselme ozellikleri
                    VStack(alignment: .leading, spacing: 6) {
                        premiumFeature(text: "Sinirsiz swipe")
                        premiumFeature(text: "6 fotograf yukleme")
                        premiumFeature(text: "Kimin begendigini gor")
                        premiumFeature(text: "Gelismis filtreler")
                        premiumFeature(text: "Reklamsiz deneyim")
                    }
                    .padding(.vertical, 4)

                    GlowButton(
                        title: "Premium'a Yukselt",
                        icon: "crown.fill",
                        style: .primary,
                        size: .medium
                    ) {
                        // Premium satin alma ekrani
                    }
                }
            }
        }
    }

    /// Premium ozellik satiri
    @ViewBuilder
    private func premiumFeature(text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption)
                .foregroundColor(.gmGreen)
            Text(text)
                .font(.caption)
                .foregroundColor(.gmTextSecondary)
        }
    }

    // MARK: - Destek bolumu

    @ViewBuilder
    private var supportSection: some View {
        settingsSection(title: "Destek", icon: "questionmark.circle.fill") {
            settingsRow(icon: "questionmark.circle", title: "Yardim", color: .gmCyan, hasChevron: true)
            settingsRow(icon: "text.bubble", title: "SSS", color: .gmCyan, hasChevron: true)
            settingsRow(icon: "envelope", title: "Bize Ulasin", color: .gmCyan, hasChevron: true)

            Divider().background(Color.gmBorder)

            settingsRow(
                icon: "hand.raised.fill",
                title: "Gizlilik Politikasi",
                color: .gmTextTertiary,
                hasChevron: true
            )
            settingsRow(
                icon: "doc.text",
                title: "Kullanim Kosullari",
                color: .gmTextTertiary,
                hasChevron: true
            )
        }
    }

    // MARK: - Hesap islemleri bolumu

    @ViewBuilder
    private var accountActionsSection: some View {
        VStack(spacing: 12) {
            // Cikis yap
            Button {
                showSignOutAlert = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.body.weight(.medium))
                    Text("Cikis Yap")
                        .font(.body.weight(.semibold))
                    Spacer()
                }
                .foregroundColor(.gmRed)
                .padding(16)
                .background(Color.gmRed.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Color.gmRed.opacity(0.2), lineWidth: 1)
                )
            }

            // Hesabi sil
            Button {
                showDeleteAccountAlert = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "trash.fill")
                        .font(.body.weight(.medium))
                    Text("Hesabi Sil")
                        .font(.body.weight(.semibold))
                    Spacer()
                }
                .foregroundColor(.gmRed.opacity(0.7))
                .padding(16)
                .background(Color.gmCardBg)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Color.gmBorder, lineWidth: 1)
                )
            }
        }
    }

    // MARK: - Versiyon bilgisi

    @ViewBuilder
    private var versionInfo: some View {
        VStack(spacing: 4) {
            Text(AppConstants.App.name)
                .font(.caption.weight(.semibold))
                .foregroundColor(.gmTextTertiary)
            Text("v1.0.0 (1)")
                .font(.caption2)
                .foregroundColor(.gmTextTertiary.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color.gmTextSecondary, Color.gmSurface)
            }
        }
    }

    // MARK: - Yeniden kullanilabilir bilesenler

    /// Ayarlar bolum konteyner
    @ViewBuilder
    private func settingsSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Bolum basligi
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.gmPurple)
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.gmTextPrimary)
            }

            VStack(spacing: 10) {
                content()
            }
            .padding(16)
            .gamingCard()
        }
    }

    /// Ayarlar satiri (navigasyonlu)
    @ViewBuilder
    private func settingsRow(
        icon: String,
        title: String,
        subtitle: String? = nil,
        color: Color = .gmTextSecondary,
        hasChevron: Bool = false
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body.weight(.medium))
                .foregroundColor(color)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.gmTextPrimary)

                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gmTextTertiary)
                }
            }

            Spacer()

            if hasChevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmTextTertiary)
            }
        }
        .padding(.vertical, 4)
    }

    /// Toggle satiri
    @ViewBuilder
    private func settingsToggle(
        icon: String,
        title: String,
        subtitle: String? = nil,
        color: Color,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body.weight(.medium))
                .foregroundColor(color)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.gmTextPrimary)

                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gmTextTertiary)
                }
            }

            Spacer()

            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(.gmPurple)
        }
        .padding(.vertical, 2)
    }

    // MARK: - Yardimci metodlar

    /// Mevcut tercih degerlerini yukleme
    private func loadPreferences() {
        guard let prefs = viewModel.user?.preferences else { return }
        ageRangeMin = Double(prefs.ageRange.min)
        ageRangeMax = Double(prefs.ageRange.max)
        maxDistance = Double(prefs.maxDistance)
        selectedGenders = Set(prefs.preferredGenders)
    }

    /// Maskelenmis e-posta
    private var maskedEmail: String {
        // Firebase Auth'dan e-posta alinir; burada ornek gosterim
        guard let email = viewModel.user?.gamerTag else {
            return "Giris yapilmamis"
        }
        let parts = email.split(separator: "@")
        guard parts.count == 2 else { return email }
        let name = String(parts[0])
        let domain = String(parts[1])
        if name.count <= 2 {
            return "\(name)@\(domain)"
        }
        let masked = String(name.prefix(2)) + String(repeating: "*", count: max(name.count - 2, 3))
        return "\(masked)@\(domain)"
    }
}

// MARK: - Onizleme

#Preview("SettingsView") {
    SettingsView(viewModel: ProfileViewModel())
}
