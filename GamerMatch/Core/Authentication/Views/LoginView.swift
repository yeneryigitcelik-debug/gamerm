import SwiftUI
import AuthenticationServices

// MARK: - Giris ekrani
// E-posta/sifre ile giris, Apple ile giris ve sifre sifirlama islemlerini icerir.
// Koyu oyuncu temasinda neon vurgularla tasarlanmistir.

struct LoginView: View {

    // MARK: - Ortam ve durum

    @EnvironmentObject var authViewModel: AuthViewModel

    @State private var email = ""
    @State private var password = ""
    @State private var showResetPassword = false
    @State private var resetEmail = ""
    @State private var showResetAlert = false
    @State private var resetAlertMessage = ""

    /// Animasyon icin kullanilan gradient fazi
    @State private var animateGradient = false

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                // Arka plan
                backgroundView

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        Spacer()
                            .frame(height: 40)

                        // Logo ve uygulama adi
                        headerSection

                        // Giris formu
                        formSection

                        // Giris butonu
                        signInButton

                        // Sifremi unuttum
                        forgotPasswordButton

                        // Ayirici
                        dividerSection

                        // Apple ile giris
                        appleSignInButton

                        // Kayit ol yonlendirmesi
                        signUpLink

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
            .navigationBarHidden(true)
            .alert("common.error", isPresented: $authViewModel.showError) {
                Button("common.ok", role: .cancel) {}
            } message: {
                Text(authViewModel.errorMessage ?? String(localized: "common.unknownError"))
            }
            .sheet(isPresented: $showResetPassword) {
                resetPasswordSheet
            }
        }
    }

    // MARK: - Arka plan

    private var backgroundView: some View {
        ZStack {
            Color.gmDarkBg
                .ignoresSafeArea()

            // Animasyonlu gradient daireler
            Circle()
                .fill(Color.gmPurple.opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: animateGradient ? 50 : -50, y: -200)

            Circle()
                .fill(Color.gmPink.opacity(0.1))
                .frame(width: 250, height: 250)
                .blur(radius: 70)
                .offset(x: animateGradient ? -60 : 60, y: 200)

            Circle()
                .fill(Color.gmCyan.opacity(0.08))
                .frame(width: 200, height: 200)
                .blur(radius: 60)
                .offset(x: 100, y: animateGradient ? 50 : -50)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                animateGradient.toggle()
            }
        }
    }

    // MARK: - Baslik bolumu

    private var headerSection: some View {
        VStack(spacing: 12) {
            // Oyun kontrol ikonu
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .neonGlow(color: .gmPurple, radius: 20)
                .padding(.bottom, 8)

            // Uygulama adi
            Text(AppConstants.App.name)
                .font(.system(size: 36, weight: .black))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink, .gmCyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            // Slogan
            Text(AppConstants.App.tagline)
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
        }
        .padding(.bottom, 20)
    }

    // MARK: - Form bolumu

    private var formSection: some View {
        VStack(spacing: 16) {
            // E-posta alani
            gamingTextField(
                icon: "envelope.fill",
                placeholder: String(localized: "auth.email"),
                text: $email,
                keyboardType: .emailAddress,
                isSecure: false
            )

            // Sifre alani
            gamingTextField(
                icon: "lock.fill",
                placeholder: String(localized: "auth.password"),
                text: $password,
                keyboardType: .default,
                isSecure: true
            )
        }
    }

    // MARK: - Gaming stilinde metin alani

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

    // MARK: - Giris butonu

    private var signInButton: some View {
        GlowButton(
            title: String(localized: "auth.signIn"),
            icon: "arrow.right.circle.fill",
            style: .primary,
            size: .large,
            isLoading: authViewModel.isLoading
        ) {
            Task {
                await authViewModel.signIn(email: email, password: password)
            }
        }
    }

    // MARK: - Sifremi unuttum

    private var forgotPasswordButton: some View {
        Button {
            resetEmail = email
            showResetPassword = true
        } label: {
            Text("auth.forgotPassword")
                .font(.subheadline.weight(.medium))
                .foregroundColor(.gmPurple)
        }
    }

    // MARK: - Ayirici

    private var dividerSection: some View {
        HStack(spacing: 16) {
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.gmBorder)

            Text("common.or")
                .font(.caption)
                .foregroundColor(.gmTextTertiary)

            Rectangle()
                .frame(height: 1)
                .foregroundColor(.gmBorder)
        }
        .padding(.horizontal, 8)
    }

    // MARK: - Apple ile giris

    private var appleSignInButton: some View {
        SignInWithAppleButton(.signIn) { request in
            request.requestedScopes = [.fullName, .email]
        } onCompletion: { result in
            switch result {
            case .success(let authorization):
                handleAppleSignIn(authorization)
            case .failure(let error):
                authViewModel.errorMessage = error.localizedDescription
                authViewModel.showError = true
            }
        }
        .signInWithAppleButtonStyle(.white)
        .frame(height: 52)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.gmBorder, lineWidth: 1)
        )
    }

    // MARK: - Apple giris islemcisi

    private func handleAppleSignIn(_ authorization: ASAuthorization) {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let identityToken = appleIDCredential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8) else {
            return
        }

        Task {
            // Gercek uygulamada nonce server-side olusturulur
            await authViewModel.signInWithApple(idToken: tokenString, nonce: "")
        }
    }

    // MARK: - Kayit ol yonlendirmesi

    private var signUpLink: some View {
        NavigationLink {
            SignUpView()
                .environmentObject(authViewModel)
        } label: {
            HStack(spacing: 4) {
                Text("auth.noAccount")
                    .foregroundColor(.gmTextSecondary)

                Text("auth.signUp")
                    .foregroundColor(.gmPurple)
                    .fontWeight(.bold)
            }
            .font(.subheadline)
        }
        .padding(.top, 8)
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

                Text("auth.signIn.loading")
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

    // MARK: - Sifre sifirlama sayfasi

    private var resetPasswordSheet: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                VStack(spacing: 24) {
                    Image(systemName: "envelope.badge.shield.half.filled")
                        .font(.system(size: 48))
                        .foregroundColor(.gmPurple)
                        .neonGlow(color: .gmPurple, radius: 12)
                        .padding(.top, 32)

                    VStack(spacing: 8) {
                        Text("auth.resetPassword.title")
                            .font(.title2.weight(.bold))
                            .foregroundColor(.gmTextPrimary)

                        Text("auth.resetPassword.subtitle")
                            .font(.subheadline)
                            .foregroundColor(.gmTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    gamingTextField(
                        icon: "envelope.fill",
                        placeholder: String(localized: "auth.resetPassword.emailPlaceholder"),
                        text: $resetEmail,
                        keyboardType: .emailAddress,
                        isSecure: false
                    )
                    .padding(.horizontal, 24)

                    GlowButton(
                        title: String(localized: "auth.resetPassword.send"),
                        icon: "paperplane.fill",
                        style: .primary,
                        size: .large,
                        isLoading: authViewModel.isLoading
                    ) {
                        Task {
                            await authViewModel.resetPassword(email: resetEmail)
                            showResetPassword = false
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("common.close") {
                        showResetPassword = false
                    }
                    .foregroundColor(.gmPurple)
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Onizleme

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
