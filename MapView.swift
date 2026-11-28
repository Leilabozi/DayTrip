import SwiftUI
import MapKit

struct MapView: View {
    let stops: [Stop]
    @Binding var cameraPosition: MapCameraPosition

    var body: some View {
        Map(position: $cameraPosition) {
            ForEach(stops) { stop in
                Annotation(stop.name, coordinate: stop.coordinate) {
                    ZStack {
                        Circle().fill(.background).frame(width: 30, height: 30)
                        Image(systemName: "mappin.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.red, .white)
                            .font(.title2)
                    }
                }
            }
        }
        .mapControls {
            MapCompass()
            MapPitchToggle()
            MapUserLocationButton()
        }
    }
}
