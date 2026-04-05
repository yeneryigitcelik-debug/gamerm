import SwiftUI

// MARK: - Kayit ekrani
// Yeni kullanici kaydi icin gerekli bilgileri toplayan form ekrani.
// Oyuncu adi, e-posta, sifre, yas ve cinsiyet bilgilerini icerir.

struct SignUpView: View {

    // MARK: - Ortam ve durum

    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var displayName = ""
    @State private var gamerTag = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var birthDate = Calendar.current.date(
        byAdding: .year, value: -18, to: Date()
    ) ?? Date()
    @State private var selectedGender: Gender? = nil
    @State private var showDatePicker = false

    /// Form dogrulama hata mesajlari
    @State private var validationErrors: [String] = []
    @State private var showValidation = false

    /// Animasyon icin gradient fazi
    @State private var animateGradient = false

    // MARK: - Hesaplanan ozellikler

    /// Dogum tarihinden yas hesaplama
    private var calculatedAge: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year], from: birthDate, to: Date())
        return components.year ?? 0
    }

    /// Tarih secici icin minimum ve maksimum tarihler
    private var dateRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let minDate = calendar.date(byAdding: .year, value: -AppConstants.App.maxAge, to: Date()) ?? Date()
        let maxDate = calendar.date(byAdding: .year, value: -AppConstants.App.minAge, to: Date()) ?? Date()
        return minDate...maxDate
    }

    /// Formatin tamamlanip tamamlanmadigini kontrol eder
    private var isFormValid: Bool {
        !displayName.isEmpty &&
        !gamerTag.isEmpty &&
        !email.isEmpty &&
        !password.isEmpty &&
        password == confirmPassword &&
        password.count >= 6 &&
        calculatedAge >= AppConstants.App.minAge &&
        selectedGender != nil
    }

    // MARK: - Govde

    var body: some View {
        ZStack {
            // Arka plan
            backgroundView

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Baslik
                    headerSection
                        .padding(.top, 16)

                    // Kisisel bilgiler formu
                    personalInfoSection

                    // Hesap bilgileri formu
                    accountInfoSection

                    // Yas secimi
                    ageSection

                    // Cinsiyet secimi
                    genderSection

                    // Dogrulama hatalari
                    if showValidation && !validationErrors.isEmpty {
                        validationErrorsSection
                    }

                    // Kayit ol butonu
                    signUpButton
                        .padding(.top, 8)

                    // Giris sayfasina don
                    backToLoginLink

                    Spacer()
                        .frame(height: 40)
                }
                .padding(.horizontal, 24)
            }
            .scrollDismissesKeyboard(.interactively)

            // Yukleme katmani
            if authViewModel.isLoading {
                loadingOverlay
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("common.back")
                    }
                    .foregroundColor(.gmPurple)
                    .font(.subheadline.weight(.medium))
                }
            }
        }
        .alert("common.error", isPresented: $authViewModel.showError) {
            Button("common.ok", role: .cancel) {}
        } message: {
            Text(authViewModel.errorMessage ?? String(localized: "common.unknownError"))
        }
    }

    // MARK: - Arka plan

    private var backgroundView: some View {
        ZStack {
            Color.gmDarkBg
                .ignoresSafeArea()

            Circle()
                .fill(Color.gmCyan.opacity(0.12))
                .frame(width: 280, height: 280)
                .blur(radius: 70)
                .offset(x: animateGradient ? 40 : -40, y: -180)

            Circle()
                .fill(Color.gmPurple.opacity(0.1))
                .frame(width: 220, height: 220)
                .blur(radius: 60)
                .offset(x: animateGradient ? -50 : 50, y: 250)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                animateGradient.toggle()
            }
        }
    }

    // MARK: - Baslik bolumu

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "person.badge.plus")
                .font(.system(size: 40))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmCyan, .gmPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .neonGlow(color: .gmCyan, radius: 16)

            Text("auth.signUp.createAccount")
                .font(.title.weight(.bold))
                .foregroundColor(.gmTextPrimary)

            Text("auth.signUp.tagline")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
        }
        .padding(.bottom, 8)
    }

    // MARK: - Kisisel bilgiler

    private var personalInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle(String(localized: "auth.signUp.section.personalInfo"))

            // Gorunen ad
            gamingTextField(
                icon: "person.fill",
                placeholder: String(localized: "auth.signUp.displayName"),
                text: $displayName,
                keyboardType: .default,
                isSecure: false
            )

            // Oyuncu etiketi
            HStack(spacing: 0) {
                // @ ikon gostergesi
                HStack(spacing: 8) {
                    Text("@")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.gmCyan)
                }
                .frame(width: 44)
                .frame(height: 52)
                .background(Color.gmCardBg)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 14,
                        bottomLeadingRadius: 14,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 0
                    )
                )
                .overlay(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 14,
                        bottomLeadingRadius: 14,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 0
                    )
                    .stroke(Color.gmBorder, lineWidth: 1)
                )

                TextField(
                    "",
                    text: $gamerTag,
                    prompt: Text("auth.signUp.gamerTag")
                        .foregroundColor(.gmTextTertiary)
                )
                .foregroundColor(.gmTextPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, 12)
                .frame(height: 52)
                .background(Color.gmSurface)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 0,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 14,
                        topTrailingRadius: 14
                    )
                )
                .overlay(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 0,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 14,
                        topTrailingRadius: 14
                    )
                    .stroke(Color.gmBorder, lineWidth: 1)
                )
            }

            // GamerTag uzunluk bilgisi
            if !gamerTag.isEmpty {
                Text(String(format: String(localized: "auth.signUp.gamerTagCharCount"), gamerTag.count, AppConstants.Profile.gamerTagMaxLength))
                    .font(.caption2)
                    .foregroundColor(
                        gamerTag.count > AppConstants.Profile.gamerTagMaxLength
                            ? .gmRed : .gmTextTertiary
                    )
                    .padding(.leading, 4)
            }
        }
    }

    // MARK: - Hesap bilgileri

    private var accountInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle(String(localized: "auth.signUp.section.accountInfo"))

            // E-posta
            gamingTextField(
                icon: "envelope.fill",
                placeholder: String(localized: "auth.email"),
                text: $email,
                keyboardType: .emailAddress,
                isSecure: false
            )

            // Sifre
            gamingTextField(
                icon: "lock.fill",
                placeholder: String(localized: "auth.signUp.passwordHint"),
                text: $password,
                keyboardType: .default,
                isSecure: true
            )

            // Sifre tekrar
            gamingTextField(
                icon: "lock.rotation",
                placeholder: String(localized: "auth.confirmPassword"),
                text: $confirmPassword,
                keyboardType: .default,
                isSecure: true
            )

            // Sifre eslesmesi gostergesi
            if !confirmPassword.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: password == confirmPassword ? "checkmark.circle.fill" : "xmark.circle.fill")
                    Text(password == confirmPassword ? "auth.signUp.passwordsMatch" : "auth.signUp.passwordsMismatch")
                }
                .font(.caption)
                .foregroundColor(password == confirmPassword ? .gmGreen : .gmRed)
                .padding(.leading, 4)
            }
        }
    }

    // MARK: - Yas secimi

    private var ageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(String(localized: "auth.signUp.birthdate"))

            Button {
                withAnimation(.spring(response: 0.35)) {
                    showDatePicker.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "calendar")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gmPurple)
                        .frame(width: 20)

                    Text(birthDate.dateString)
                        .foregroundColor(.gmTextPrimary)

                    Spacer()

                    Text(String(format: String(localized: "auth.signUp.ageYears"), calculatedAge))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(calculatedAge >= AppConstants.App.minAge ? .gmGreen : .gmRed)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(
                            (calculatedAge >= AppConstants.App.minAge ? Color.gmGreen : Color.gmRed)
                                .opacity(0.15)
                        )
                        .clipShape(Capsule())

                    Image(systemName: showDatePicker ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.gmTextTertiary)
                }
                .padding(.horizontal, 16)
                .frame(height: 52)
                .background(Color.gmSurface)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.gmBorder, lineWidth: 1)
                )
            }

            if showDatePicker {
                DatePicker(
                    "",
                    selection: $birthDate,
                    in: dateRange,
                    displayedComponents: .date
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .colorScheme(.dark)
                .frame(maxHeight: 160)
                .padding(.horizontal, 8)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if calculatedAge < AppConstants.App.minAge {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(String(format: String(localized: "auth.signUp.minAgeWarning"), AppConstants.App.minAge))
                }
                .font(.caption)
                .foregroundColor(.gmRed)
                .padding(.leading, 4)
            }
        }
    }

    // MARK: - Cinsiyet secimi

    private var genderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(String(localized: "auth.signUp.gender"))

            HStack(spacing: 10) {
                ForEach(Gender.allCases, id: \.self) { gender in
                    genderChip(gender)
                }
            }
        }
    }

    /// Cinsiyet secim cipi
    private func genderChip(_ gender: Gender) -> some View {
        let isSelected = selectedGender == gender

        return Button {
            withAnimation(.spring(response: 0.3)) {
                selectedGender = gender
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: gender.iconName)
                    .font(.system(size: 20))

                Text(gender.displayName)
                    .font(.caption.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 68)
            .foregroundColor(isSelected ? .white : .gmTextSecondary)
            .background(isSelected ? Color.gmPurple.opacity(0.3) : Color.gmSurface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? Color.gmPurple : Color.gmBorder,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .shadow(
                color: isSelected ? Color.gmPurple.opacity(0.3) : .clear,
                radius: 8,
                x: 0,
                y: 0
            )
        }
    }

    // MARK: - Dogrulama hatalari

    private var validationErrorsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(validationErrors, id: \.self) { error in
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.caption)
                    Text(error)
                        .font(.caption)
                }
                .foregroundColor(.gmRed)
            }
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Kayit ol butonu

    private var signUpButton: some View {
        GlowButton(
            title: String(localized: "auth.signUp"),
            icon: "person.badge.plus",
            style: .primary,
            size: .large,
            isLoading: authViewModel.isLoading
        ) {
            validateAndSignUp()
        }
    }

    // MARK: - Girise don yonlendirmesi

    private var backToLoginLink: some View {
        Button {
            dismiss()
        } label: {
            HStack(spacing: 4) {
                Text("auth.hasAccount")
                    .foregroundColor(.gmTextSecondary)

                Text("auth.signIn")
                    .foregroundColor(.gmPurple)
                    .fontWeight(.bold)
            }
            .font(.subheadline)
        }
        .padding(.top, 4)
    }

    // MARK: - Yukleme katmani

    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .gmPurple))
                    .scaleEffect(1.5)

                Text("auth.signUp.loading")
                    .font(.subheadline)
                    .foregroundColor(.gmTextSecondary)
            }
            .padding(32)
            .background(Color.gmCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gmBorder, lineWidth: 1)
            )
        }
    }

    // MARK: - Yardimci gorunumler

    /// Bolum basligi
    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.gmTextSecondary)
            .padding(.leading, 4)
    }

    /// Gaming stilinde metin alani
    @ViewBuilder
    private func gamingTextField(
        icon: String,
        placeholder: String,
        text: Binding<String>,
        keyboardType: UIKeyboardType,
        isSecure: Bool
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gmPurple)
                .frame(width: 20)

            if isSecure {
                SecureField("", text: text, prompt: Text(placeholder).foregroundColor(.gmTextTertiary))
                    .foregroundColor(.gmTextPrimary)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } else {
                TextField("", text: text, prompt: Text(placeholder).foregroundColor(.gmTextTertiary))
                    .foregroundColor(.gmTextPrimary)
                    .keyboardType(keyboardType)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(Color.gmSurface)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.gmBorder, lineWidth: 1)
        )
    }

    // MARK: - Dogrulama ve kayit

    private func validateAndSignUp() {
        validationErrors.removeAll()

        if displayName.trimmingCharacters(in: .whitespaces).isEmpty {
            validationErrors.append(String(localized: "auth.signUp.validation.displayNameRequired"))
        }
        if gamerTag.count < AppConstants.Profile.gamerTagMinLength {
            validationErrors.append(String(format: String(localized: "auth.signUp.validation.gamerTagMin"), AppConstants.Profile.gamerTagMinLength))
        }
        if gamerTag.count > AppConstants.Profile.gamerTagMaxLength {
            validationErrors.append(String(format: String(localized: "auth.signUp.validation.gamerTagMax"), AppConstants.Profile.gamerTagMaxLength))
        }
        if email.trimmingCharacters(in: .whitespaces).isEmpty || !email.contains("@") {
            validationErrors.append(String(localized: "auth.error.invalidEmail"))
        }
        if password.count < 6 {
            validationErrors.append(String(localized: "auth.signUp.validation.passwordMin"))
        }
        if password != confirmPassword {
            validationErrors.append(String(localized: "auth.error.passwordMismatch"))
        }
        if calculatedAge < AppConstants.App.minAge {
            validationErrors.append(String(format: String(localized: "auth.signUp.validation.minAge"), AppConstants.App.minAge))
        }
        if selectedGender == nil {
            validationErrors.append(String(localized: "auth.signUp.validation.selectGender"))
        }

        showValidation = true

        guard validationErrors.isEmpty, let gender = selectedGender else { return }

        Task {
            await authViewModel.signUp(
                email: email.trimmingCharacters(in: .whitespaces).lowercased(),
                password: password,
                displayName: displayName.trimmingCharacters(in: .whitespaces),
                gamerTag: gamerTag.trimmingCharacters(in: .whitespaces),
                age: calculatedAge,
                gender: gender
            )
        }
    }
}

// MARK: - Onizleme

#Preview {
    NavigationStack {
        SignUpView()
            .environmentObject(AuthViewModel())
    }
}
