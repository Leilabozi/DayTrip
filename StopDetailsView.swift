import SwiftUI
import MapKit

struct StopDetailsView: View {
    let stop: Stop
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteAlert = false
    @State private var region: MKCoordinateRegion

    @EnvironmentObject private var store: TripStore
    @State private var showingNoteSheet = false
    @State private var showingEditSheet = false
    @State private var draftName: String = ""
    @State private var draftSummary: String = ""
    @State private var draftDuration: Double = 45
    @State private var noteText: String = ""

    init(stop: Stop) {
        self.stop = stop
        _region = State(initialValue: MKCoordinateRegion(center: stop.coordinate,
                                                         span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Hero image with safer aspect, keeps corners rounded
                Image(stop.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 240)
                    .clipShape(RoundedCorner(radius: 28, corners: [.bottomLeft, .bottomRight]))
                    .overlay(alignment: .topLeading) {
                        LinearGradient(colors: [Color.black.opacity(0.28), .clear], startPoint: .top, endPoint: .center)
                            .clipShape(RoundedCorner(radius: 28, corners: [.bottomLeft, .bottomRight]))
                    }

                VStack(alignment: .leading, spacing: 16) {
                    // Title + time
                    VStack(alignment: .leading, spacing: 6) {
                        Text(stop.name)
                            .font(.title.bold())
                            .lineLimit(2)
                            .minimumScaleFactor(0.9)
                        Text("9:00 AM – 10:00 AM")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Time window, 9 to 10 AM")
                    }

                    // Action buttons as equally sized tiles
                    HStack(spacing: 12) {
                        actionTile(title: "Add Note", systemImage: "note.text") { showingNoteSheet = true }
                        Spacer()
                        actionTile(title: "Edit", systemImage: "pencil") { showingEditSheet = true }
                        actionTile(title: "Delete", systemImage: "trash", role: .destructive) { showingDeleteAlert = true }
                    }

                    // Details card with better rhythm and dividers
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Image(systemName: "mappin.and.ellipse")
                                .foregroundStyle(.secondary)
                            Text(stop.address)
                                .font(.body)
                        }

                        Divider()

                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "text.justify")
                                .foregroundStyle(.secondary)
                            Text(stop.summary)
                                .font(.body)
                                .foregroundStyle(.secondary)
                        }

                        Divider()

                        HStack(spacing: 10) {
                            Image(systemName: "clock")
                                .foregroundStyle(.secondary)
                            Text("Suggested time: \(stop.durationMinutes) minutes")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(16)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

                    // Map card
                    Map(initialPosition: .region(region)) {
                        Marker(stop.name, coordinate: stop.coordinate)
                    }
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(.quaternary, lineWidth: 1)
                    )
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 100) // leave space for sticky button
            }
        }
        .alert("Delete Stop?", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                // In a fuller implementation we would also remove the stop from the trip's data source.
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action can’t be undone.")
        }
        .sheet(isPresented: $showingNoteSheet) {
            NavigationStack {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Add Note for \(stop.name)").font(.headline)
                    TextEditor(text: $noteText)
                        .frame(minHeight: 160)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.quaternary))
                    Spacer()
                }
                .padding()
                .navigationTitle("Add Note")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showingNoteSheet = false } }
                    ToolbarItem(placement: .confirmationAction) { Button("Save") { saveNote(); showingNoteSheet = false } }
                }
                .onAppear {
                    noteText = stop.note ?? ""
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            NavigationStack {
                Form {
                    Section("Details") {
                        TextField("Name", text: $draftName)
                        TextField("Summary", text: $draftSummary, axis: .vertical)
                        HStack {
                            Text("Duration")
                            Spacer()
                            Slider(value: $draftDuration, in: 10...240, step: 5) {
                                Text("Duration")
                            }
                            .frame(maxWidth: 180)
                            Text("\(Int(draftDuration))m").foregroundStyle(.secondary)
                        }
                    }
                }
                .navigationTitle("Edit Stop")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showingEditSheet = false } }
                    ToolbarItem(placement: .confirmationAction) { Button("Save") { saveEdits(); showingEditSheet = false } }
                }
                .onAppear {
                    draftName = stop.name
                    draftSummary = stop.summary
                    draftDuration = Double(stop.durationMinutes)
                }
            }
        }
        .navigationTitle("Stop Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func actionTile(title: String, systemImage: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        Button(role: role, action: action) {
            VStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.body)
                Text(title)
                    .font(.footnote)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.bordered)
    }

    private func saveNote() {
        guard let tripIndex = store.trips.firstIndex(where: { $0.stops.contains(stop) }),
              let stopIndex = store.trips[tripIndex].stops.firstIndex(of: stop) else { return }
        store.trips[tripIndex].stops[stopIndex].note = noteText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func saveEdits() {
        guard let tripIndex = store.trips.firstIndex(where: { $0.stops.contains(stop) }),
              let stopIndex = store.trips[tripIndex].stops.firstIndex(of: stop) else { return }
        store.trips[tripIndex].stops[stopIndex].name = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        store.trips[tripIndex].stops[stopIndex].summary = draftSummary.trimmingCharacters(in: .whitespacesAndNewlines)
        store.trips[tripIndex].stops[stopIndex].durationMinutes = Int(draftDuration)
    }
}

fileprivate struct RoundedCorner: Shape {
    var radius: CGFloat = 12
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
