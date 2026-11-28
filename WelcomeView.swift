import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject private var store: TripStore
    @State private var showingTripEditor = false
    @State private var createdTripID: UUID? = nil

    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Image(systemName: "mappin.and.ellipse.circle.fill")
                    .font(.system(size: 64))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.blue, .green)
                Text("DayTrip")
                    .font(.largeTitle).bold()
                Text("Plan a day. See more.")
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image("ba_hero")
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(radius: 8)
                .padding(.horizontal)

            Spacer()

            // NavigationLink triggered by createdTripID to go to TripOverviewView
            if let tripID = createdTripID {
                NavigationLink(
                    destination: TripOverviewView(tripID: tripID),
                    isActive: .constant(true),
                    label: { EmptyView() }
                )
                .hidden()
            }

            // PrimaryButton to start a new trip and present TripEditorView sheet
            PrimaryButton(title: "Start a New Trip", systemImage: "plus") {
                showingTripEditor = true
            }
        }
        .padding()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    MyTripsView()
                } label: {
                    Label("My Trips", systemImage: "list.bullet")
                }
            }
        }
        // Sheet presenting TripEditorView to create a new trip
        .sheet(isPresented: $showingTripEditor) {
            TripEditorView { newTrip in
                store.trips.append(newTrip)
                createdTripID = newTrip.id
                showingTripEditor = false
            }
        }
    }
}
