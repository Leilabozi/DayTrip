import SwiftUI

struct MyTripsView: View {
    @EnvironmentObject private var store: TripStore
    // New state property to control the presentation of TripEditorView
    @State private var showingTripEditor = false

    var body: some View {
        List {
            Section("Buenos Aires") {
                ForEach(store.trips) { trip in
                    NavigationLink {
                        TripOverviewView(tripID: trip.id)
                    } label: {
                        TripRow(trip: trip)
                    }
                }
            }
        }
        // New toolbar with plus button to present TripEditorView
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingTripEditor = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        // Present TripEditorView as a sheet when showingTripEditor is true
        .sheet(isPresented: $showingTripEditor) {
            TripEditorView { newTrip in
                store.trips.append(newTrip)
            }
        }
        .navigationTitle("My Trips")
    }
}

struct TripRow: View {
    let trip: Trip

    var body: some View {
        HStack(spacing: 12) {
            // Choose icon based on trip city
            Image(systemName: iconName(for: trip.city))
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
                .padding(12)
                .background(Color.blue.opacity(0.1))
                .foregroundStyle(Color.blue)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(trip.title).font(.headline)
                Text(trip.city).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }

    // Determine SF Symbol icon name for each city
    private func iconName(for city: String) -> String {
        switch city {
        case "Buenos Aires":
            // Using a relevant SF Symbol for Buenos Aires
            return "building.columns"
        default:
            // Default SF Symbol for other cities
            return "mappin.and.ellipse"
        }
    }
}
