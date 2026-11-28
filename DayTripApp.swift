import SwiftUI

@main
struct DayTripApp: App {
    @StateObject private var tripStore = TripStore()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                WelcomeView()
            }
            .environmentObject(tripStore)
        }
    }
}
