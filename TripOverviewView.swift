import SwiftUI
import MapKit

struct TripOverviewView: View {
    @EnvironmentObject private var store: TripStore
    let tripID: UUID

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: -34.6037, longitude: -58.3816),
            span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
        )
    )
    @State private var showingAddStop = false

    private var tripBinding: Binding<Trip> {
        guard let index = store.trips.firstIndex(where: { $0.id == tripID }) else {
            fatalError("Trip not found")
        }
        return $store.trips[index]
    }

    var body: some View {
        let trip = tripBinding.wrappedValue

        VStack(spacing: 0) {
            MapView(stops: trip.stops, cameraPosition: $cameraPosition)
                .frame(height: 280)

            List {
                Section("Itinerary") {
                    ForEach(trip.stops) { stop in
                        NavigationLink {
                            StopDetailsView(stop: stop)
                        } label: {
                            StopRow(stop: stop)
                        }
                    }
                    .onMove { from, to in
                        tripBinding.wrappedValue.stops.move(fromOffsets: from, toOffset: to)
                    }
                    .onDelete { indexSet in
                        tripBinding.wrappedValue.stops.remove(atOffsets: indexSet)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle(trip.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
            ToolbarItem(placement: .bottomBar) {
                Button {
                    showingAddStop = true
                } label: {
                    Label("Add Stop", systemImage: "plus.circle.fill")
                }
            }
        }
        .sheet(isPresented: $showingAddStop) {
            AddStopView(existing: Set(trip.stops)) { newStop in
                tripBinding.wrappedValue.stops.append(newStop)
            }
        }
    }
}

struct StopRow: View {
    let stop: Stop
    var body: some View {
        HStack(spacing: 12) {
            Image(stop.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 4) {
                Text(stop.name).font(.headline)
                Text(stop.address).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(stop.durationMinutes)m")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
