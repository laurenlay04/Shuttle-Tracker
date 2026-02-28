import SwiftUI
import MapKit

struct MapHomeView: View {
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var pulse = false

    var body: some View {
        ZStack {
            Map(position: $position) {
                UserAnnotation {
                    ZStack {
                        // Pulsing ring
                        Circle()
                            .fill(Color.blue.opacity(0.25))
                            .frame(width: pulse ? 40 : 20, height: pulse ? 40 : 20)
                            .animation(
                                .easeOut(duration: 1.2).repeatForever(autoreverses: false),
                                value: pulse
                            )

                        // Solid blue dot
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                            )
                    }
                }
            }
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .ignoresSafeArea()
        }
        .onAppear { pulse = true }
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
