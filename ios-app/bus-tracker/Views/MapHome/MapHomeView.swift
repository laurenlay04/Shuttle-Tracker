import SwiftUI
import MapKit

struct MapHomeView: View {
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)

    var body: some View {
        Map(position: $position) {
            UserAnnotation()
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .ignoresSafeArea()
    }
}

// MARK: - Navigation Destination

/// Navigation destination for trip planning
struct TripPlanDestination: Hashable {
    let originLat: Double
    let originLon: Double
    let destinationLat: Double
    let destinationLon: Double
    let destinationName: String
}
