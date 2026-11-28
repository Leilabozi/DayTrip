import SwiftUI
import MapKit

struct StopDetailsView: View {
    let stop: Stop
    @State private var region: MKCoordinateRegion

    init(stop: Stop) {
        self.stop = stop
        _region = State(initialValue: MKCoordinateRegion(center: stop.coordinate,
                                                         span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)))
    }

    var body: some View {
        ScrollView {
            Image(stop.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 220)
                .clipped()

            VStack(alignment: .leading, spacing: 12) {
                Text(stop.name).font(.title).bold()
                Text(stop.summary)
                    .foregroundStyle(.secondary)

                HStack(alignment: .firstTextBaseline) {
                    Image(systemName: "mappin.and.ellipse")
                    Text(stop.address)
                    Spacer()
                    Button {
                        let url = URL(string: "http://maps.apple.com/?daddr=\(stop.coordinate.latitude),\(stop.coordinate.longitude)")!
                        UIApplication.shared.open(url)
                    } label: {
                        Label("Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                    }.buttonStyle(.bordered)
                }

                Map(initialPosition: .region(region)) {
                    Marker(stop.name, coordinate: stop.coordinate)
                }
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Text("Suggested time: \(stop.durationMinutes) minutes")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Stop Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
