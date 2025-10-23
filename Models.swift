
import Foundation

struct Profile: Codable, Identifiable, Hashable {
    let id: UUID
    var email: String?
    var display_name: String?
    var device_token: String?
    var created_at: Date?
}

struct Room: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var is_public: Bool
}

struct RoomMember: Codable, Hashable {
    var room_id: UUID
    var user_id: UUID
    var joined_at: Date?
}

struct Message: Codable, Identifiable, Hashable {
    var id: Int64
    var room_id: UUID
    var user_id: UUID
    var content: String
    var created_at: Date?
}

struct TimetableEntry: Codable, Identifiable, Hashable {
    var id: Int64?
    var user_id: UUID?
    var weekday: Int
    var starts_at: String // "HH:mm:ss"
    var ends_at: String
    var subject: String
    var teacher: String?
    var room: String?
}

struct HomeworkItem: Codable, Identifiable, Hashable {
    var id: Int64?
    var user_id: UUID?
    var title: String
    var due_date: String // "YYYY-MM-DD"
    var notes: String?
    var done: Bool?
}
