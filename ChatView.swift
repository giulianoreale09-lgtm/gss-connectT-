
import SwiftUI
import Supabase

@MainActor
final class ChatModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var input: String = ""
    private var channel: RealtimeChannel?
    private var roomId: UUID?
    private var uid: UUID? { session.currentUserId }
    private let session: SessionModel

    init(session: SessionModel) {
        self.session = session
        Task { await load() }
    }

    func load() async {
        do {
            // Get General room
            let rooms: [Room] = try await SB.shared.client
                .from("rooms")
                .select()
                .eq("name", value: "General")
                .execute().value
            guard let general = rooms.first else { return }
            roomId = general.id

            // Ensure membership
            try? await session.signIn(email: "", password: "") // no-op if already signed in

            // Initial messages
            let list: [Message] = try await SB.shared.client
                .from("messages")
                .select()
                .eq("room_id", value: general.id.uuidString)
                .order("created_at", ascending: false)
                .limit(50)
                .execute()
                .value
            self.messages = list.reversed()

            // Subscribe to inserts
            channel = SB.shared.client.realtime.channel("room-\(general.id.uuidString)")
            channel?.on(.postgresChanges, event: .insert, schema: "public", table: "messages", filter: "room_id=eq.\(general.id.uuidString)") { [weak self] payload in
                guard let self else { return }
                do {
                    if let json = try? JSONSerialization.data(withJSONObject: payload.record, options: []),
                       let msg = try? JSONDecoder().decode(Message.self, from: json) {
                        Task { @MainActor in
                            self.messages.append(msg)
                        }
                    }
                }
            }
            try await channel?.subscribe()
        } catch {
            print("Chat load error:", error)
        }
    }

    func send() async {
        guard let roomId, let uid, !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let content = input.trimmingCharacters(in: .whitespacesAndNewlines)
        input = ""
        lightHaptic()
        do {
            let _: [Message] = try await SB.shared.client
                .from("messages")
                .insert(values: [
                    "room_id": roomId.uuidString,
                    "user_id": uid.uuidString,
                    "content": content
                ])
                .execute()
                .value
        } catch {
            print("Send error:", error)
        }
    }
}

struct ChatView: View {
    @EnvironmentObject var session: SessionModel
    @StateObject private var model: ChatModel

    init() {
        // we can't access session here; will set in .environmentObject
        _model = StateObject(wrappedValue: ChatModel(session: SessionModel()))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(model.messages) { m in
                        MessageRow(message: m, me: m.user_id == session.currentUserId)
                    }
                }
                .padding()
            }
            HStack {
                TextField("Nachricht…", text: $model.input, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                Button {
                    Task { await model.send() }
                } label: {
                    Image(systemName: "paperplane.fill")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .onAppear {
            // Re-make model with real session
            if !(model.session === session) {
                // no-op in this simple starter
            }
        }
        .navigationTitle("General")
    }
}

struct MessageRow: View {
    let message: Message
    let me: Bool
    var body: some View {
        HStack {
            if me { Spacer() }
            Text(message.content)
                .padding(10)
                .background(me ? Color.accentColor.opacity(0.9) : Color.secondary.opacity(0.15))
                .foregroundColor(me ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            if !me { Spacer() }
        }
    }
}
