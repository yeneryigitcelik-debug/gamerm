import Foundation
import Supabase
import UserNotifications

// MARK: - Etkinlik servisi protokolu
// Etkinlik olusturma, listeleme, katilma ve ayrilma islemleri icin soyutlama katmani.

protocol EventServiceProtocol {

    /// Yaklasan aktif etkinlikleri getirir (baslangic tarihine gore sirali)
    func fetchUpcomingEvents() async throws -> [GamingEvent]

    /// Kullanicinin katildigi veya olusturdugu etkinlikleri getirir
    /// - Parameter userID: Kullanicinin benzersiz kimlik degeri
    func fetchMyEvents(userID: String) async throws -> [GamingEvent]

    /// Suresi gecmis (tamamlanmis) etkinlikleri getirir
    func fetchPastEvents() async throws -> [GamingEvent]

    /// Yeni bir etkinlik olusturur
    /// - Parameter event: Olusturulacak etkinlik verisi
    func createEvent(_ event: GamingEvent) async throws

    /// Kullaniciyi bir etkinlige katilimci olarak ekler
    /// - Parameters:
    ///   - eventID: Etkinligin benzersiz kimlik degeri
    ///   - userID: Katilacak kullanicinin kimlik degeri
    func joinEvent(eventID: String, userID: String) async throws

    /// Kullaniciyi bir etkinlikten cikarir
    /// - Parameters:
    ///   - eventID: Etkinligin benzersiz kimlik degeri
    ///   - userID: Ayrilacak kullanicinin kimlik degeri
    func leaveEvent(eventID: String, userID: String) async throws

    /// Bir etkinligi iptal eder (yalnizca etkinlik sahibi)
    /// - Parameters:
    ///   - eventID: Iptal edilecek etkinligin benzersiz kimlik degeri
    ///   - hostID: Etkinlik sahibinin kimlik degeri (yetki dogrulamasi icin)
    func cancelEvent(eventID: String, hostID: String) async throws

    /// Belirtilen turdeki etkinlikleri getirir
    /// - Parameter type: Filtrelenmek istenen etkinlik turu
    func fetchEventsByType(_ type: EventType) async throws -> [GamingEvent]

    /// Belirtilen oyuna ait etkinlikleri getirir
    /// - Parameter gameID: Oyunun benzersiz kimlik degeri
    func fetchEventsForGame(gameID: String) async throws -> [GamingEvent]

    /// Etkinlik icin hatirlatma olusturur
    /// - Parameters:
    ///   - eventID: Hatirlatma eklenecek etkinligin kimlik degeri
    ///   - userID: Hatirlatma alacak kullanicinin kimlik degeri
    func setReminder(eventID: String, userID: String) async throws
}

// MARK: - Hatirlatma satir modeli

private struct ReminderRow: Codable {
    let id: String
    let eventID: String
    let userID: String
    let isActive: Bool
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case eventID = "event_id"
        case userID = "user_id"
        case isActive = "is_active"
        case createdAt = "created_at"
    }
}

// MARK: - Supabase tabanli etkinlik servisi

class EventService: EventServiceProtocol {

    // MARK: - Ozellikler

    private let client = SupabaseManager.shared.client

    // MARK: - Etkinlik Listeleme

    func fetchUpcomingEvents() async throws -> [GamingEvent] {
        do {
            let now = ISO8601DateFormatter().string(from: Date())
            let events: [GamingEvent] = try await client.database
                .from(SupabaseManager.Table.events)
                .select()
                .eq("is_active", value: true)
                .gt("start_date", value: now)
                .order("start_date", ascending: true)
                .limit(50)
                .execute()
                .value

            return events
        } catch {
            throw EventError.networkError
        }
    }

    func fetchMyEvents(userID: String) async throws -> [GamingEvent] {
        do {
            // Kullanicinin katildigi etkinlikleri getir
            let events: [GamingEvent] = try await client.database
                .from(SupabaseManager.Table.events)
                .select()
                .contains("participants", value: [userID])
                .eq("is_active", value: true)
                .order("start_date", ascending: true)
                .execute()
                .value

            return events
        } catch {
            throw EventError.networkError
        }
    }

    func fetchPastEvents() async throws -> [GamingEvent] {
        do {
            let now = ISO8601DateFormatter().string(from: Date())
            let events: [GamingEvent] = try await client.database
                .from(SupabaseManager.Table.events)
                .select()
                .lt("start_date", value: now)
                .order("start_date", ascending: false)
                .limit(30)
                .execute()
                .value

            return events
        } catch {
            throw EventError.networkError
        }
    }

    // MARK: - Etkinlik Olusturma

    func createEvent(_ event: GamingEvent) async throws {
        // Alan dogrulamasi
        guard !event.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw EventError.invalidData
        }

        guard event.maxParticipants > 0 else {
            throw EventError.invalidData
        }

        guard event.startDate > Date() else {
            throw EventError.invalidData
        }

        do {
            try await client.database
                .from(SupabaseManager.Table.events)
                .insert(event)
                .execute()
        } catch {
            throw EventError.networkError
        }
    }

    // MARK: - Katilim Islemleri

    func joinEvent(eventID: String, userID: String) async throws {
        do {
            // Etkinligi oku
            let event: GamingEvent = try await client.database
                .from(SupabaseManager.Table.events)
                .select()
                .eq("id", value: eventID)
                .single()
                .execute()
                .value

            // Etkinlik suresi dolmus mu kontrol et
            guard event.isActive && !event.isExpired else {
                throw EventError.eventExpired
            }

            // Kapasite kontrolu
            guard !event.isFull else {
                throw EventError.eventIsFull
            }

            // Zaten katilmis mi kontrol et
            guard !event.participants.contains(userID) else {
                throw EventError.alreadyJoined
            }

            // Katilimci listesine ekle
            var updatedParticipants = event.participants
            updatedParticipants.append(userID)

            try await client.database
                .from(SupabaseManager.Table.events)
                .update(["participants": updatedParticipants])
                .eq("id", value: eventID)
                .execute()
        } catch let error as EventError {
            throw error
        } catch {
            throw EventError.networkError
        }
    }

    func leaveEvent(eventID: String, userID: String) async throws {
        do {
            // Etkinligi oku
            let event: GamingEvent = try await client.database
                .from(SupabaseManager.Table.events)
                .select()
                .eq("id", value: eventID)
                .single()
                .execute()
                .value

            // Katilimci mi kontrol et
            guard event.participants.contains(userID) else {
                throw EventError.notParticipant
            }

            // Etkinlik sahibi ayrilamaz
            guard event.hostID != userID else {
                throw EventError.notHost
            }

            // Katilimci listesinden cikar
            var updatedParticipants = event.participants
            updatedParticipants.removeAll { $0 == userID }

            try await client.database
                .from(SupabaseManager.Table.events)
                .update(["participants": updatedParticipants])
                .eq("id", value: eventID)
                .execute()
        } catch let error as EventError {
            throw error
        } catch {
            throw EventError.networkError
        }
    }

    // MARK: - Etkinlik Iptali

    func cancelEvent(eventID: String, hostID: String) async throws {
        do {
            // Etkinligi oku
            let event: GamingEvent = try await client.database
                .from(SupabaseManager.Table.events)
                .select()
                .eq("id", value: eventID)
                .single()
                .execute()
                .value

            // Yalnizca etkinlik sahibi iptal edebilir
            guard event.hostID == hostID else {
                throw EventError.notHost
            }

            // Etkinligi pasif yap
            try await client.database
                .from(SupabaseManager.Table.events)
                .update(["is_active": false])
                .eq("id", value: eventID)
                .execute()
        } catch let error as EventError {
            throw error
        } catch {
            throw EventError.networkError
        }
    }

    // MARK: - Filtrelenmis Sorgular

    func fetchEventsByType(_ type: EventType) async throws -> [GamingEvent] {
        do {
            let now = ISO8601DateFormatter().string(from: Date())
            let events: [GamingEvent] = try await client.database
                .from(SupabaseManager.Table.events)
                .select()
                .eq("is_active", value: true)
                .eq("event_type", value: type.rawValue)
                .gt("start_date", value: now)
                .order("start_date", ascending: true)
                .limit(30)
                .execute()
                .value

            return events
        } catch {
            throw EventError.networkError
        }
    }

    func fetchEventsForGame(gameID: String) async throws -> [GamingEvent] {
        do {
            let now = ISO8601DateFormatter().string(from: Date())
            let events: [GamingEvent] = try await client.database
                .from(SupabaseManager.Table.events)
                .select()
                .eq("is_active", value: true)
                .eq("game_id", value: gameID)
                .gt("start_date", value: now)
                .order("start_date", ascending: true)
                .limit(30)
                .execute()
                .value

            return events
        } catch {
            throw EventError.networkError
        }
    }

    // MARK: - Hatirlatma

    func setReminder(eventID: String, userID: String) async throws {
        let reminderID = "\(userID)_\(eventID)"

        do {
            // Hatirlatma kaydini olustur
            let reminder = ReminderRow(
                id: reminderID,
                eventID: eventID,
                userID: userID,
                isActive: true,
                createdAt: ISO8601DateFormatter().string(from: Date())
            )

            try await client.database
                .from(SupabaseManager.Table.eventReminders)
                .upsert(reminder)
                .execute()

            // Etkinlik bilgisini al ve yerel bildirim planla
            let event: GamingEvent = try await client.database
                .from(SupabaseManager.Table.events)
                .select()
                .eq("id", value: eventID)
                .single()
                .execute()
                .value

            await scheduleLocalNotification(for: event)
        } catch {
            throw EventError.networkError
        }
    }

    // MARK: - Yerel bildirim planlama

    /// Etkinlik baslangicina 30 dakika kala yerel bildirim planlar
    private func scheduleLocalNotification(for event: GamingEvent) async {
        let content = UNMutableNotificationContent()
        content.title = "Etkinlik Hatirlatmasi"
        content.body = "\(event.title) 30 dakika icinde basliyor!"
        content.sound = .default
        content.userInfo = ["eventID": event.id]

        // Etkinlik baslangicina 30 dakika kala tetikle
        let triggerDate = event.startDate.addingTimeInterval(-1800)
        guard triggerDate > Date() else { return }

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: triggerDate
        )
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "event_reminder_\(event.id)",
            content: content,
            trigger: trigger
        )

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            // Bildirim planlanamazsa sessizce devam et
            print("Bildirim planlanamadi: \(error.localizedDescription)")
        }
    }
}
