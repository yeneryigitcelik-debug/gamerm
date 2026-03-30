import Foundation

// MARK: - String dogrulama uzantilari
extension String {

    /// Gecerli bir e-posta adresi olup olmadigini kontrol eder
    var isValidEmail: Bool {
        let pattern = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return range(of: pattern, options: .regularExpression) != nil
    }

    /// Gecerli bir gamer tag olup olmadigini kontrol eder
    /// Kurallar: 3-20 karakter, harf, rakam ve alt cizgi
    var isValidGamerTag: Bool {
        let pattern = #"^[A-Za-z0-9_]{3,20}$"#
        return range(of: pattern, options: .regularExpression) != nil
    }

    /// Gecerli bir sifre olup olmadigini kontrol eder
    /// Kurallar: En az 8 karakter, en az 1 buyuk harf, en az 1 rakam
    var isValidPassword: Bool {
        guard count >= 8 else { return false }

        let uppercasePattern = #"[A-Z]"#
        let digitPattern = #"[0-9]"#

        let hasUppercase = range(of: uppercasePattern, options: .regularExpression) != nil
        let hasDigit = range(of: digitPattern, options: .regularExpression) != nil

        return hasUppercase && hasDigit
    }

    /// Gecerli bir Discord etiketi olup olmadigini kontrol eder
    /// Eski format: Kullanici#0000 | Yeni format: kullaniciadi (2-32 karakter)
    var isValidDiscordTag: Bool {
        // Eski format: KullaniciAdi#1234
        let legacyPattern = #"^.{2,32}#[0-9]{4}$"#
        if range(of: legacyPattern, options: .regularExpression) != nil {
            return true
        }

        // Yeni format: kullaniciadi (2-32 karakter, kucuk harf, rakam, nokta, alt cizgi)
        let newPattern = #"^[a-z0-9_.]{2,32}$"#
        return range(of: newPattern, options: .regularExpression) != nil
    }

    /// Bas ve sondaki bosluklar ve yeni satirlar temizlenmis hali
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// String'in bos olmadigini kontrol eder (bosluklar dahil)
    var isNotEmpty: Bool {
        !trimmed.isEmpty
    }
}
