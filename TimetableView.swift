
import SwiftUI

@MainActor
final class TimetableModel: ObservableObject {
    @Published var entries: [TimetableEntry] = []
    @Published var selectedWeekday: Int = 1

    func load() async {
        do {
            let list: [TimetableEntry] = try await SB.shared.client
                .from("timetable_entries")
                .select()
                .order("weekday")
                .order("starts_at")
                .execute()
                .value
            self.entries = list
        } catch {
            print("timetable load error", error)
        }
    }

    func add(_ e: TimetableEntry) async {
        do {
            let _: [TimetableEntry] = try await SB.shared.client
                .from("timetable_entries")
                .insert(values: [
                    "weekday": e.weekday,
                    "starts_at": e.starts_at,
                    "ends_at": e.ends_at,
                    "subject": e.subject,
                    "teacher": e.teacher ?? "",
                    "room": e.room ?? ""
                ])
                .execute()
                .value
            await load()
            await NotificationManager.shared.scheduleFor(entry: e, minutesBefore: 10)
        } catch {
            print("timetable add error", error)
        }
    }
}

struct TimetableView: View {
    @StateObject var model = TimetableModel()
    let weekdays = ["Mo","Di","Mi","Do","Fr","Sa","So"]

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Tag", selection: $model.selectedWeekday) {
                    ForEach(1...7, id: \.self) { w in Text(weekdays[w-1]).tag(w) }
                }
                .pickerStyle(.segmented)
                .padding()

                List {
                    ForEach(model.entries.filter { $0.weekday == model.selectedWeekday }) { e in
                        VStack(alignment: .leading) {
                            Text(e.subject).bold()
                            Text("\(e.starts_at.prefix(5))–\(e.ends_at.prefix(5))  •  \(e.teacher ?? "—")  •  \(e.room ?? "—")")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }

                NavigationLink("Neuen Termin hinzufügen") {
                    AddEntryView(onSave: { entry in
                        Task { await model.add(entry) }
                    })
                }
                .buttonStyle(.borderedProminent)
                .padding()
            }
            .navigationTitle("Stundenplan")
            .task { await model.load() }
        }
    }
}

struct AddEntryView: View {
    var onSave: (TimetableEntry) -> Void
    @Environment(\.dismiss) var dismiss
    @State private var subject = ""
    @State private var teacher = ""
    @State private var room = ""
    @State private var weekday = 1
    @State private var start = "08:00:00"
    @State private var end = "08:45:00"

    var body: some View {
        Form {
            TextField("Fach", text: $subject)
            TextField("Lehrer", text: $teacher)
            TextField("Raum", text: $room)
            Picker("Wochentag", selection: $weekday) {
                Text("Mo").tag(1); Text("Di").tag(2); Text("Mi").tag(3)
                Text("Do").tag(4); Text("Fr").tag(5); Text("Sa").tag(6); Text("So").tag(7)
            }
            TextField("Beginn HH:mm:ss", text: $start)
            TextField("Ende HH:mm:ss", text: $end)
            PrimaryButton(title: "Speichern") {
                let e = TimetableEntry(id: nil, user_id: nil, weekday: weekday, starts_at: start, ends_at: end, subject: subject, teacher: teacher, room: room)
                onSave(e)
                dismiss()
            }
        }.navigationTitle("Neuer Termin")
    }
}
