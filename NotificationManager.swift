
import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()

    func requestPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            print("Notifications granted:", granted)
        } catch {
            print("Notification permission error:", error)
        }
    }

    func scheduleFor(entry: TimetableEntry, minutesBefore: Int) async {
        // Schedule for the next occurrence of the entry.weekday at starts_at minus minutesBefore
        // This is a simple example; production should handle timezones and past times robustly.
        let comps = startsComponents(weekday: entry.weekday, time: entry.starts_at, minutesBefore: minutesBefore)
        let content = UNMutableNotificationContent()
        content.title = "Nächste Stunde: \(entry.subject)"
        var sub = ""
        if let t = entry.teacher, !t.isEmpty { sub += t }
        if let r = entry.room, !r.isEmpty { sub += (sub.isEmpty ? "" : " • ") + "Raum \(r)" }
        content.body = sub.isEmpty ? "Es geht gleich los." : sub
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: "tt-\(entry.weekday)-\(entry.subject)-\(entry.starts_at)", content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(req)
    }

    private func startsComponents(weekday: Int, time: String, minutesBefore: Int) -> DateComponents {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        var hour = parts.count > 0 ? parts[0] : 8
        var minute = parts.count > 1 ? parts[1] : 0
        var total = hour * 60 + minute - minutesBefore
        if total < 0: total = 0
        hour = total / 60; minute = total % 60

        var comps = DateComponents()
        comps.weekday = weekday == 7 ? 1 : weekday + 1 // Swift uses 1=Sunday
        comps.hour = hour
        comps.minute = minute
        return comps
    }
}
