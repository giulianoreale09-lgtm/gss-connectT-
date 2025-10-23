
import SwiftUI

@MainActor
final class HomeworkModel: ObservableObject {
    @Published var items: [HomeworkItem] = []
    func load() async {
        do {
            let list: [HomeworkItem] = try await SB.shared.client
                .from("homework").select().order("due_date").execute().value
            self.items = list
        } catch { print("homework load error", error) }
    }
    func add(title: String, dueDate: Date, notes: String) async {
        let df = DateFormatter(); df.dateFormat = "yyyy-MM-dd"
        let val = ["title": title, "due_date": df.string(from: dueDate), "notes": notes] as [String : Any]
        do {
            let _: [HomeworkItem] = try await SB.shared.client.from("homework").insert(values: val).execute().value
            await load()
        } catch { print("homework add error", error) }
    }
    func toggleDone(item: HomeworkItem) async {
        do {
            let _: [HomeworkItem] = try await SB.shared.client.from("homework")
                .update(values: ["done": !(item.done ?? false)])
                .eq("id", value: item.id ?? -1)
                .execute().value
            await load()
        } catch { print("homework toggle error", error) }
    }
}

struct HomeworkView: View {
    @StateObject var model = HomeworkModel()
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(model.items) { i in
                    HStack {
                        Button {
                            Task { await model.toggleDone(item: i) }
                        } label: {
                            Image(systemName: (i.done ?? false) ? "checkmark.circle.fill" : "circle")
                        }.buttonStyle(.plain)

                        VStack(alignment: .leading) {
                            Text(i.title).font(.headline)
                            Text(i.due_date).font(.caption).foregroundStyle(.secondary)
                            if let n = i.notes, !n.isEmpty { Text(n).font(.footnote) }
                        }
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Hausaufgaben")
            .toolbar {
                Button { showAdd = true } label: { Image(systemName: "plus.circle.fill") }
            }
            .sheet(isPresented: $showAdd) {
                AddHomeworkView { title, date, notes in
                    Task { await model.add(title: title, dueDate: date, notes: notes) }
                }
            }
            .task { await model.load() }
        }
    }
}

struct AddHomeworkView: View {
    var onSave: (String, Date, String) -> Void
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var date = Date()
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Titel", text: $title)
                DatePicker("Fällig am", selection: $date, displayedComponents: .date)
                TextField("Notizen", text: $notes, axis: .vertical)
                PrimaryButton(title: "Speichern") {
                    onSave(title, date, notes)
                    dismiss()
                }
            }
            .navigationTitle("Neue Aufgabe")
        }
    }
}
