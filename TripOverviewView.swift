import SwiftUI
import MapKit

struct TripOverviewView: View {
    @EnvironmentObject private var store: TripStore
    @StateObject private var locationManager = LocationManager()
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
                if locationManager.authorizationStatus == .notDetermined || locationManager.authorizationStatus == .denied || locationManager.authorizationStatus == .restricted {
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Enable Location", systemImage: "location")
                                .font(.headline)
                            Text("Allow location access to identify where you are and get better directions.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            HStack {
                                Button("Allow Location") {
                                    locationManager.requestWhenInUseAuthorization()
                                }
                                .buttonStyle(.borderedProminent)

                                if locationManager.authorizationStatus == .denied || locationManager.authorizationStatus == .restricted {
                                    Button("Open Settings") {
                                        if let url = URL(string: UIApplication.openSettingsURLString) {
                                            UIApplication.shared.open(url)
                                        }
                                    }
                                    .buttonStyle(.bordered)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Itinerary") {
                    ForEach(trip.stops) { stop in
                        NavigationLink {
                            StopDetailsView(stop: stop)
                        } label: {
                            StopRow(stop: stop)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button {
                                let encodedName = stop.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                                let url = URL(string: "http://maps.apple.com/?daddr=\(stop.coordinate.latitude),\(stop.coordinate.longitude)&q=\(encodedName)")!
                                UIApplication.shared.open(url)
                            } label: {
                                Label("Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                            }
                            .tint(.blue)

                            Button {
                                // TODO: Hook up edit stop flow
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.orange)

                            Button(role: .destructive) {
                                if let index = tripBinding.wrappedValue.stops.firstIndex(of: stop) {
                                    tripBinding.wrappedValue.stops.remove(at: index)
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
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
        .task {
            if locationManager.authorizationStatus == .authorizedAlways || locationManager.authorizationStatus == .authorizedWhenInUse {
                locationManager.startUpdating()
            }
        }
    }
}

struct StopRow: View {
    let stop: Stop
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            // Centered pin badge
            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.12))
                Image(systemName: "mappin.and.ellipse")
                    .font(.title3)
                    .foregroundStyle(.red)
            }
            .frame(width: 28, height: 56)

            // Title + subtitle centered to the same vertical space
            VStack(alignment: .leading, spacing: 2) {
                Text(stop.name)
                    .font(.headline)
                    .lineLimit(1)
                Text(stop.address)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .frame(height: 56, alignment: .center)

            Spacer(minLength: 8)

            // Optional thumbnail kept smaller to avoid pulling center up
            Image(stop.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Text("\(stop.durationMinutes)m")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(minHeight: 64)
        .contentShape(Rectangle())
    }
}
