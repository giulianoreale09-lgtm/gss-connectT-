
import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            ChatView().tabItem { Label("Chat", systemImage: "bubble.left.and.bubble.right") }
            TimetableView().tabItem { Label("Stundenplan", systemImage: "calendar") }
            HomeworkView().tabItem { Label("Hausaufgaben", systemImage: "checklist") }
            SettingsView().tabItem { Label("Profil", systemImage: "person.crop.circle") }
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var session: SessionModel
    @State private var name = ""
    @State private var info = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Konto") {
                    Text(session.currentUserId?.uuidString ?? "—").font(.footnote).foregroundStyle(.secondary)
                    Button("Abmelden") {
                        Task { await session.signOut() }
                    }.foregroundStyle(.red)
                }
                Section("Über") {
                    Text("GSS Connect ist eine Schul‑App mit Chat, Stundenplan & Hausaufgaben.")
                    Text("developed by Giuliano").font(.caption2).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Einstellungen")
        }
    }
}
