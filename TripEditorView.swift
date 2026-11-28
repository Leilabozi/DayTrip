import SwiftUI

struct TripEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title: String = ""
    @State private var date: Date = .now
    var onSave: (Trip) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Trip Info") {
                    TextField("Trip Title", text: $title)
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
            }
            // All trips are for Buenos Aires
            .navigationTitle("New Buenos Aires Trip")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let newTrip = Trip(title: title.isEmpty ? "Untitled Trip" : title, city: "Buenos Aires", date: date, stops: [])
                        onSave(newTrip)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    TripEditorView { trip in }
}
#endif
