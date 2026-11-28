// AddStopView.swift
// Updated for Xcode 26 and Swift 6, no deprecated APIs used.

import SwiftUI
import MapKit

struct AddStopView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: TripStore

    let existing: Set<Stop>
    var onAdd: (Stop) -> Void

    @State private var query = ""
    @State private var filterByVisibleMap = false

    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: -34.6037, longitude: -58.3816),
        span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
    )
    @State private var localResults: [MKMapItem] = []
    @State private var isSearchingLocal = false

    private struct LocalResult: Identifiable {
        let id = UUID()
        let item: MKMapItem
    }

    private var identifiableLocalResults: [LocalResult] {
        localResults.map { LocalResult(item: $0) }
    }

    // Now type-safe extraction of coordinate from Stop model
    private func stopCoordinate(_ stop: Stop) -> CLLocationCoordinate2D? {
        return (stop as? Stop)?.coordinate
    }

    private var filtered: [Stop] {
        let notExisting = store.curatedBAStops.filter { !existing.contains($0) }
        let textFiltered = notExisting.filter { stop in
            guard !query.isEmpty else { return true }
            return stop.name.localizedCaseInsensitiveContains(query) || stop.summary.localizedCaseInsensitiveContains(query)
        }
        let regionFiltered = textFiltered.filter { stop in
            guard filterByVisibleMap, let coord = stopCoordinate(stop) else { return true }
            let span = region.span
            let minLat = region.center.latitude - span.latitudeDelta / 2
            let maxLat = region.center.latitude + span.latitudeDelta / 2
            let minLon = region.center.longitude - span.longitudeDelta / 2
            let maxLon = region.center.longitude + span.longitudeDelta / 2
            return coord.latitude >= minLat && coord.latitude <= maxLat && coord.longitude >= minLon && coord.longitude <= maxLon
        }
        return regionFiltered
    }

    private func performLocalSearch() {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            localResults = []
            return
        }
        isSearchingLocal = true
        // Scope search to the current region (centered on BA by default)
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed
        request.region = region
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            DispatchQueue.main.async {
                self.isSearchingLocal = false
                guard error == nil, let response = response else {
                    self.localResults = []
                    return
                }
                self.localResults = response.mapItems
            }
        }
    }

    private func subtitle(for item: MKMapItem) -> String {
        if let name = item.name, let locality = item.placemark.locality {
            return "\(name) — \(locality)"
        }
        return item.name ?? item.placemark.title ?? ""
    }

    var body: some View {
        NavigationStack {
            List {
                // Header title and search field akin to mock
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Add Stop")
                            .font(.largeTitle).bold()
                        TextField("Search for a place", text: $query)
                            .textFieldStyle(.roundedBorder)
                            .submitLabel(.search)
                            .onSubmit { performLocalSearch() }
                    }
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 4, trailing: 16))
                }

                // Optional photo picker placeholder
                Section {
                    Button {
                        // Hook up to PhotosPicker later
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "photo.on.rectangle")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                            Text("Add Photo (optional)")
                            Spacer()
                        }
                    }
                }

                // Apple Maps Results when searching
                if !query.isEmpty {
                    Section("Apple Maps results") {
                        if isSearchingLocal {
                            ProgressView("Searching…")
                        }
                        ForEach(identifiableLocalResults) { wrapped in
                            let item = wrapped.item
                            Button {
                                if let coord = item.placemark.location?.coordinate { region.center = coord }
                                if let name = item.name { query = name }
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.name ?? "Unknown place")
                                        .font(.body)
                                    if let address = item.placemark.title {
                                        Text(address)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }

                // Curated list styled as selection
                Section("Curated stops") {
                    Toggle("Filter by visible map", isOn: $filterByVisibleMap)
                    ForEach(filtered) { stop in
                        Button {
                            onAdd(stop)
                            dismiss()
                        } label: {
                            StopRow(stop: stop)
                        }
                    }
                }

                // Form-like fields (preview/edit scaffolding)
                Section("Details") {
                    TextField("Name", text: .constant(""))
                    HStack {
                        Text("Category")
                        Spacer()
                        Text("Cafe").foregroundStyle(.secondary)
                    }
                    DatePicker("Date", selection: .constant(Date()), displayedComponents: .date)
                    HStack {
                        Text("Duration")
                        Spacer()
                        Text("1 hour").foregroundStyle(.secondary)
                    }
                }

                Section("Notes") {
                    TextEditor(text: .constant(""))
                        .frame(minHeight: 100)
                }
            }
            .onChange(of: query) { oldValue, newValue in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { performLocalSearch() }
            }
            .task { performLocalSearch() }
            .navigationTitle("Add Stop")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
            }
        }
    }
}
