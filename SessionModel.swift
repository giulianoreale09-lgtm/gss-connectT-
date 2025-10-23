
import Foundation
import Supabase
import UserNotifications

@MainActor
final class SessionModel: ObservableObject {
    @Published var isLoggedIn = false
    @Published var currentUserId: UUID?

    func load() async {
        let _ = SB.shared // ensure client initialized
        await refreshSession()
        await NotificationManager.shared.requestPermission()
    }

    func refreshSession() async {
        do {
            if let user = try await SB.shared.client.auth.session.user {
                currentUserId = user.id
                isLoggedIn = true
                // Ensure profile row exists
                try await SB.shared.client
                    .from("profiles")
                    .insert(values: ["id": user.id, "email": user.email ?? ""])
                    .execute()
            } else {
                isLoggedIn = false
            }
        } catch {
            // Ignore "duplicate key" when profile already exists
            if "\(error)".contains("duplicate key value") {
                isLoggedIn = true
            } else {
                print("Session refresh error:", error)
            }
        }
    }

    func signUp(email: String, password: String) async throws {
        let _ = try await SB.shared.client.auth.signUp(email: email, password: password)
        try await Task.sleep(nanoseconds: 400_000_000)
        await refreshSession()
    }

    func signIn(email: String, password: String) async throws {
        let _ = try await SB.shared.client.auth.signIn(email: email, password: password)
        await refreshSession()
        try? await ensureGeneralMembership()
    }

    func signOut() async {
        try? await SB.shared.client.auth.signOut()
        isLoggedIn = false
        currentUserId = nil
    }

    private func ensureGeneralMembership() async throws {
        guard let uid = currentUserId else { return }
        // Fetch "General" room id
        let rooms: [Room] = try await SB.shared.client
            .from("rooms")
            .select()
            .eq("name", value: "General")
            .execute()
            .value
        guard let general = rooms.first else { return }
        let _: [RoomMember] = try await SB.shared.client
            .from("room_members")
            .insert(values: ["room_id": general.id.uuidString, "user_id": uid.uuidString])
            .execute()
            .value
    }
}
