import SwiftUI

// MARK: - Profil duzenleme ekrani
// Kullanicinin fotograflarini, temel bilgilerini, oyun tercihlerini ve bagli hesaplarini
// duzenlemesine olanak tanir. Fotograf izgarasi, form alanlari ve dogrulama icerirr.

struct EditProfileView: View {

    // MARK: - Durum yonetimi

    @ObservedObject var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss

    // MARK: - Form durumlari

    @State private var displayName: String = ""
    @State private var gamerTag: String = ""
    @State private var bio: String = ""
    @State private var selectedGender: Gender = .male
    @State private var selectedPlatforms: Set<GamingPlatform> = []
    @State private var selectedGamingStyle: GamingStyle = .casual
    @State private var selectedSkillLevel: SkillLevel = .average
    @State private var selectedTraits: Set<GamerTrait> = []
    @State private var favoriteGames: [Game] = []

    // MARK: - Hesap baglanti durumlari

    @State private var steamID: String = ""
    @State private var riotID: String = ""
    @State private var discordTag: String = ""
    @State private var psnID: String = ""
    @State private var xboxGamertag: String = ""
    @State private var twitchUsername: String = ""

    // MARK: - Fotograf durumlari

    @State private var showImagePicker = false
    @State private var selectedImages: [UIImage] = []
    @State private var photoToDelete: String?
    @State private var showDeletePhotoAlert = false

    // MARK: - Dogrulama

    @State private var gamerTagError: String?
    @State private var bioCharCount: Int = 0

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 24) {
                        photoGridSection
                        basicInfoSection
                        genderSection
                        favoriteGamesSection
                        platformsSection
                        gamingStyleSection
                        personalityTraitsSection
                        linkedAccountsSection
                        saveButton
                        Spacer(minLength: 32)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Profili Duzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarItems }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(selectedImages: $selectedImages, maxSelection: 1)
            }
            .alert("Fotografi Sil", isPresented: $showDeletePhotoAlert) {
                Button("Sil", role: .destructive) {
                    if let url = photoToDelete {
                        Task { await viewModel.deletePhoto(url: url) }
                    }
                }
                Button("Iptal", role: .cancel) {}
            } message: {
                Text("Bu fotografi silmek istediginize emin misiniz?")
            }
            .onChange(of: selectedImages) { _, newImages in
                if let image = newImages.first,
                   let data = image.jpegData(compressionQuality: 0.8) {
                    Task { await viewModel.uploadPhoto(imageData: data) }
                    selectedImages = []
                }
            }
            .onAppear { populateFields() }
        }
    }

    // MARK: - Fotograf izgarasi (2x3)

    @ViewBuilder
    private var photoGridSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(title: "Fotograflar", icon: "photo.on.rectangle.angled")

            let maxPhotos = (viewModel.user?.isPremium ?? false)
                ? AppConstants.Profile.maxPhotos
                : AppConstants.Profile.freeMaxPhotos

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ],
                spacing: 8
            ) {
                // Mevcut fotograflar
                ForEach(viewModel.user?.photos ?? [], id: \.self) { photoURL in
                    photoSlot(url: photoURL)
                }

                // Bos yuva(lar)
                let currentCount = viewModel.user?.photos.count ?? 0
                if currentCount < maxPhotos {
                    ForEach(0..<(maxPhotos - currentCount), id: \.self) { _ in
                        emptyPhotoSlot
                    }
                }
            }

            // Yukleme ilerleme cubugu
            if viewModel.uploadProgress > 0 && viewModel.uploadProgress < 1.0 {
                ProgressView(value: viewModel.uploadProgress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .gmPurple))
                    .padding(.top, 4)
            }
        }
        .padding(16)
        .gamingCard()
    }

    /// Dolu fotograf yuvasi
    @ViewBuilder
    private func photoSlot(url: String) -> some View {
        ZStack(alignment: .topTrailing) {
            AsyncImage(url: URL(string: url)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    photoPlaceholder
                case .empty:
                    photoPlaceholder
                        .overlay(
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .gmPurple))
                        )
                @unknown default:
                    photoPlaceholder
                }
            }
            .frame(height: 140)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Silme butonu
            Button {
                photoToDelete = url
                showDeletePhotoAlert = true
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.white, Color.gmRed)
                    .shadow(color: .black.opacity(0.5), radius: 2)
            }
            .offset(x: -4, y: 4)
        }
    }

    /// Bos fotograf yuvasi
    @ViewBuilder
    private var emptyPhotoSlot: some View {
        Button {
            showImagePicker = true
        } label: {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.gmBorder, style: StrokeStyle(lineWidth: 2, dash: [8, 4]))
                .frame(height: 140)
                .overlay(
                    VStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.gmPurple)
                        Text("Fotograf Ekle")
                            .font(.caption2.weight(.medium))
                            .foregroundColor(.gmTextTertiary)
                    }
                )
        }
    }

    /// Fotograf placeholder
    @ViewBuilder
    private var photoPlaceholder: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.gmSurface)
            .overlay(
                Image(systemName: "photo")
                    .font(.title2)
                    .foregroundColor(.gmTextTertiary)
            )
    }

    // MARK: - Temel bilgiler bolumu

    @ViewBuilder
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "Temel Bilgiler", icon: "person.fill")

            // Gorunen ad
            VStack(alignment: .leading, spacing: 4) {
                Text("Gorunen Ad")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmTextSecondary)

                TextField("", text: $displayName, prompt: Text("Gorunen adiniz").foregroundColor(.gmTextTertiary))
                    .font(.body)
                    .foregroundColor(.gmTextPrimary)
                    .padding(12)
                    .background(Color.gmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(Color.gmBorder, lineWidth: 1)
                    )
            }

            // Gamer tag
            VStack(alignment: .leading, spacing: 4) {
                Text("Gamer Tag")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmTextSecondary)

                TextField("", text: $gamerTag, prompt: Text("OyuncuAdi123").foregroundColor(.gmTextTertiary))
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.gmTextPrimary)
                    .padding(12)
                    .background(Color.gmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(
                                gamerTagError != nil ? Color.gmRed : Color.gmBorder,
                                lineWidth: 1
                            )
                    )
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .onChange(of: gamerTag) { _, newValue in
                        validateGamerTag(newValue)
                    }

                if let error = gamerTagError {
                    Text(error)
                        .font(.caption2)
                        .foregroundColor(.gmRed)
                }
            }

            // Biyografi
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Hakkinda")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.gmTextSecondary)

                    Spacer()

                    Text("\(bio.count)/\(AppConstants.Profile.maxBioLength)")
                        .font(.caption2)
                        .foregroundColor(
                            bio.count > AppConstants.Profile.maxBioLength ? .gmRed : .gmTextTertiary
                        )
                }

                TextEditor(text: $bio)
                    .font(.body)
                    .foregroundColor(.gmTextPrimary)
                    .frame(minHeight: 80, maxHeight: 120)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(Color.gmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(Color.gmBorder, lineWidth: 1)
                    )
                    .onChange(of: bio) { _, newValue in
                        if newValue.count > AppConstants.Profile.maxBioLength {
                            bio = String(newValue.prefix(AppConstants.Profile.maxBioLength))
                        }
                    }
            }
        }
        .padding(16)
        .gamingCard()
    }

    // MARK: - Cinsiyet bolumu

    @ViewBuilder
    private var genderSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(title: "Cinsiyet", icon: "person.2.fill")

            HStack(spacing: 8) {
                ForEach(Gender.allCases, id: \.self) { gender in
                    genderPill(gender: gender)
                }
            }
        }
        .padding(16)
        .gamingCard()
    }

    /// Cinsiyet secim kapsulu
    @ViewBuilder
    private func genderPill(gender: Gender) -> some View {
        let isSelected = selectedGender == gender
        Button {
            selectedGender = gender
            HapticManager.selection()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: gender.iconName)
                    .font(.body.weight(.medium))
                Text(gender.displayName)
                    .font(.caption2.weight(.semibold))
            }
            .foregroundColor(isSelected ? .white : .gmTextSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? Color.gmPurple.opacity(0.3) : Color.gmSurface)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        isSelected ? Color.gmPurple : Color.gmBorder,
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
        }
    }

    // MARK: - Favori oyunlar bolumu

    @ViewBuilder
    private var favoriteGamesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionHeader(title: "Favori Oyunlar", icon: "gamecontroller.fill")
                Spacer()
                Text("\(favoriteGames.count)/\(AppConstants.Profile.maxFavoriteGames)")
                    .font(.caption)
                    .foregroundColor(.gmTextTertiary)
            }

            if favoriteGames.isEmpty {
                Text("Henuz favori oyun eklenmedi")
                    .font(.subheadline)
                    .foregroundColor(.gmTextTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 8)
            } else {
                FlowLayout(spacing: 8) {
                    ForEach(favoriteGames) { game in
                        HStack(spacing: 4) {
                            GameBadgeView(game: game)

                            Button {
                                favoriteGames.removeAll { $0.id == game.id }
                                HapticManager.light()
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.gmRed.opacity(0.8))
                            }
                        }
                    }
                }
            }

            if favoriteGames.count < AppConstants.Profile.maxFavoriteGames {
                Button {
                    // Oyun arama/ekleme ekrani acilir
                    // Bu bir navigation link veya sheet olarak implemente edilebilir
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                            .font(.subheadline)
                        Text("Oyun Ekle")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundColor(.gmPurple)
                    .padding(.vertical, 8)
                }
            }
        }
        .padding(16)
        .gamingCard()
    }

    // MARK: - Platform bolumu

    @ViewBuilder
    private var platformsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(title: "Platformlar", icon: "desktopcomputer")

            FlowLayout(spacing: 8) {
                ForEach(GamingPlatform.allCases, id: \.self) { platform in
                    platformToggle(platform: platform)
                }
            }
        }
        .padding(16)
        .gamingCard()
    }

    /// Platform secim toggle'i
    @ViewBuilder
    private func platformToggle(platform: GamingPlatform) -> some View {
        let isSelected = selectedPlatforms.contains(platform)
        Button {
            if isSelected {
                selectedPlatforms.remove(platform)
            } else {
                selectedPlatforms.insert(platform)
            }
            HapticManager.selection()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: platform.iconName)
                    .font(.system(size: 12, weight: .medium))
                Text(platform.displayName)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(isSelected ? .white : .gmTextSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.gmPurple.opacity(0.3) : Color.gmSurface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(
                        isSelected ? Color.gmPurple : Color.gmBorder,
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
        }
    }

    // MARK: - Oyun tarzi ve yetenek seviyesi

    @ViewBuilder
    private var gamingStyleSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "Oyun Tarzi", icon: "flame.fill")

            // Oyun tarzi secimi
            VStack(alignment: .leading, spacing: 6) {
                Text("Tarz")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmTextSecondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(GamingStyle.allCases, id: \.self) { style in
                            styleChip(style: style)
                        }
                    }
                }
            }

            // Yetenek seviyesi secimi
            VStack(alignment: .leading, spacing: 6) {
                Text("Yetenek Seviyesi")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmTextSecondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(SkillLevel.allCases, id: \.self) { level in
                            skillChip(level: level)
                        }
                    }
                }
            }
        }
        .padding(16)
        .gamingCard()
    }

    /// Oyun tarzi chip'i
    @ViewBuilder
    private func styleChip(style: GamingStyle) -> some View {
        let isSelected = selectedGamingStyle == style
        Button {
            selectedGamingStyle = style
            HapticManager.selection()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: style.iconName)
                    .font(.system(size: 11, weight: .semibold))
                Text(style.displayName)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(isSelected ? .gmOrange : .gmTextSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(isSelected ? Color.gmOrange.opacity(0.15) : Color.gmSurface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(
                        isSelected ? Color.gmOrange : Color.gmBorder,
                        lineWidth: 1
                    )
            )
        }
    }

    /// Yetenek seviyesi chip'i
    @ViewBuilder
    private func skillChip(level: SkillLevel) -> some View {
        let isSelected = selectedSkillLevel == level
        Button {
            selectedSkillLevel = level
            HapticManager.selection()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: level.iconName)
                    .font(.system(size: 11, weight: .semibold))
                Text(level.displayName)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(isSelected ? .gmCyan : .gmTextSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(isSelected ? Color.gmCyan.opacity(0.15) : Color.gmSurface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(
                        isSelected ? Color.gmCyan : Color.gmBorder,
                        lineWidth: 1
                    )
            )
        }
    }

    // MARK: - Kisilik ozellikleri bolumu

    @ViewBuilder
    private var personalityTraitsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(title: "Kisilik Ozellikleri", icon: "sparkles")

            FlowLayout(spacing: 8) {
                ForEach(GamerTrait.allCases, id: \.self) { trait in
                    traitToggle(trait: trait)
                }
            }
        }
        .padding(16)
        .gamingCard()
    }

    /// Kisilik ozelligi toggle'i
    @ViewBuilder
    private func traitToggle(trait: GamerTrait) -> some View {
        let isSelected = selectedTraits.contains(trait)
        Button {
            if isSelected {
                selectedTraits.remove(trait)
            } else {
                selectedTraits.insert(trait)
            }
            HapticManager.selection()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: trait.iconName)
                    .font(.system(size: 10, weight: .semibold))
                Text(trait.displayName)
                    .font(.caption2.weight(.semibold))
            }
            .foregroundColor(isSelected ? .gmCyan : .gmTextSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? Color.gmCyan.opacity(0.1) : Color.gmSurface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(
                        isSelected ? Color.gmCyan.opacity(0.5) : Color.gmBorder,
                        lineWidth: isSelected ? 1 : 0.5
                    )
            )
        }
    }

    // MARK: - Bagli hesaplar bolumu

    @ViewBuilder
    private var linkedAccountsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "Oyun Hesaplari", icon: "link")

            accountField(title: "Steam ID", text: $steamID, placeholder: "76561198...")
            accountField(title: "Riot ID", text: $riotID, placeholder: "Oyuncu#TAG")
            accountField(title: "Discord", text: $discordTag, placeholder: "kullaniciadi")
            accountField(title: "PSN ID", text: $psnID, placeholder: "PSN kullanici adi")
            accountField(title: "Xbox Gamertag", text: $xboxGamertag, placeholder: "Xbox kullanici adi")
            accountField(title: "Twitch", text: $twitchUsername, placeholder: "Twitch kullanici adi")
        }
        .padding(16)
        .gamingCard()
    }

    /// Hesap baglanti alani
    @ViewBuilder
    private func accountField(title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(.gmTextSecondary)

            TextField("", text: text, prompt: Text(placeholder).foregroundColor(.gmTextTertiary))
                .font(.system(.subheadline, design: .monospaced))
                .foregroundColor(.gmTextPrimary)
                .padding(10)
                .background(Color.gmSurface)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(Color.gmBorder, lineWidth: 1)
                )
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
    }

    // MARK: - Kaydet butonu

    @ViewBuilder
    private var saveButton: some View {
        GlowButton(
            title: "Kaydet",
            icon: "checkmark.circle.fill",
            style: .primary,
            size: .large,
            isLoading: viewModel.isSaving
        ) {
            saveProfile()
        }
        .disabled(!isFormValid)
        .opacity(isFormValid ? 1.0 : 0.6)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button("Iptal") {
                dismiss()
            }
            .foregroundColor(.gmTextSecondary)
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button("Kaydet") {
                saveProfile()
            }
            .font(.body.weight(.semibold))
            .foregroundColor(isFormValid ? .gmPurple : .gmTextTertiary)
            .disabled(!isFormValid)
        }
    }

    // MARK: - Yardimci metodlar

    /// Mevcut kullanici verilerini form alanlarına doldurur
    private func populateFields() {
        guard let user = viewModel.user else { return }

        displayName = user.displayName
        gamerTag = user.gamerTag
        bio = user.bio
        selectedGender = user.gender
        favoriteGames = user.gamerProfile.favoriteGames
        selectedPlatforms = Set(user.gamerProfile.platforms)
        selectedGamingStyle = user.gamerProfile.gamingStyle
        selectedSkillLevel = user.gamerProfile.skillLevel
        selectedTraits = Set(user.gamerProfile.personalityTraits)

        // Bagli hesaplar
        steamID = user.gamerProfile.steamID ?? ""
        riotID = user.gamerProfile.riotID ?? ""
        discordTag = user.gamerProfile.discordTag ?? ""
        psnID = user.gamerProfile.psnID ?? ""
        xboxGamertag = user.gamerProfile.xboxGamertag ?? ""
        twitchUsername = user.gamerProfile.twitchUsername ?? ""
    }

    /// Gamer tag dogrulamasi
    private func validateGamerTag(_ tag: String) {
        if tag.isEmpty {
            gamerTagError = nil
        } else if tag.count < AppConstants.Profile.gamerTagMinLength {
            gamerTagError = "En az \(AppConstants.Profile.gamerTagMinLength) karakter olmali"
        } else if tag.count > AppConstants.Profile.gamerTagMaxLength {
            gamerTagError = "En fazla \(AppConstants.Profile.gamerTagMaxLength) karakter olmali"
        } else if !tag.isValidGamerTag {
            gamerTagError = "Sadece harf, rakam ve alt cizgi kullanilabilir"
        } else {
            gamerTagError = nil
        }
    }

    /// Formun gecerli olup olmadigini kontrol eder
    private var isFormValid: Bool {
        !displayName.trimmed.isEmpty &&
        !gamerTag.trimmed.isEmpty &&
        gamerTagError == nil &&
        bio.count <= AppConstants.Profile.maxBioLength
    }

    /// Profili kaydeder
    private func saveProfile() {
        guard isFormValid else { return }

        Task {
            // Temel bilgileri guncelle
            await viewModel.updateProfile(
                displayName: displayName,
                bio: bio,
                gamerTag: gamerTag
            )

            // Oyuncu profilini guncelle
            guard var profile = viewModel.user?.gamerProfile else { return }
            profile.favoriteGames = favoriteGames
            profile.platforms = Array(selectedPlatforms)
            profile.gamingStyle = selectedGamingStyle
            profile.skillLevel = selectedSkillLevel
            profile.personalityTraits = Array(selectedTraits)
            profile.steamID = steamID.isEmpty ? nil : steamID
            profile.riotID = riotID.isEmpty ? nil : riotID
            profile.discordTag = discordTag.isEmpty ? nil : discordTag
            profile.psnID = psnID.isEmpty ? nil : psnID
            profile.xboxGamertag = xboxGamertag.isEmpty ? nil : xboxGamertag
            profile.twitchUsername = twitchUsername.isEmpty ? nil : twitchUsername

            await viewModel.updateGamerProfile(profile)

            dismiss()
        }
    }

    /// Bolum basligi
    @ViewBuilder
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.gmPurple)
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.gmTextPrimary)
        }
    }
}

// MARK: - Onizleme

#Preview("EditProfileView") {
    EditProfileView(viewModel: ProfileViewModel())
}
