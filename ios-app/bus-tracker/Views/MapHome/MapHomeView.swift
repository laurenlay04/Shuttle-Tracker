import SwiftUI
import MapKit
import CoreLocation

struct PulsingLocationDot: View {
    @State private var pulse = false

    var body: some View {
        ZStack {
            // Pulsing ring
            Circle()
                .fill(Color.blue.opacity(pulse ? 0 : 0.3))
                .frame(width: pulse ? 44 : 14, height: pulse ? 44 : 14)
                .animation(
                    .easeOut(duration: 1.4).repeatForever(autoreverses: false),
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
        .onAppear {
            pulse = true
        }
    }
}

struct MapHomeView: View {
    @StateObject private var locationService = LocationService.shared
    @StateObject private var homeViewModel = HomeViewModel()
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var showDestinationSearch = false
    @State private var tripPlanDestination: TripPlanDestination?

    var body: some View {
        ZStack(alignment: .bottom) {
            Map(position: $position) {
                UserAnnotation {
                    PulsingLocationDot()
                } 
                ForEach(homeViewModel.vehicles) {vehicle in 
                    Annotation("", coordinate: CLLocationCoordinate2D(
                        latitude: vehicle.latitude,
                        longitude: vehicle.longitude
                )){
                        BusAnnotationView() 

                    }
                }

            }
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .ignoresSafeArea()
            .onAppear {
                locationService.requestPermission()
                homeViewModel.startPollingVehicles()
            }
            .onDisappear {
                homeViewModel.stopPollingVehicles()
            }
            .onChange(of: locationService.location) 
            { 
                _, newLocation in 
                if let location = newLocation 
                {
                    homeViewModel.fetchNearbyStops(for: location)
                }
            }

            // Bottom floating "Where to?" button
            Button(action: { showDestinationSearch = true }) {
                HStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.black)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Where to?")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.black)
                        Text("Find route")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                    }

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .sheet(isPresented: $showDestinationSearch) {
            DestinationSearchView(onDestinationSelected: { destination in
                showDestinationSearch = false

                // Navigate to trip planner with selected destination
                if let userLocation = locationService.location {
                    let destCoordinate = destination.placemark.coordinate
                    tripPlanDestination = TripPlanDestination(
                        originLat: userLocation.coordinate.latitude,
                        originLon: userLocation.coordinate.longitude,
                        destinationLat: destCoordinate.latitude,
                        destinationLon: destCoordinate.longitude,
                        destinationName: destination.name ?? "Unknown"
                    )
                }
            })
        }
        .navigationDestination(item: $tripPlanDestination) { destination in
            TripPlansView(
                originLat: destination.originLat,
                originLon: destination.originLon,
                destinationLat: destination.destinationLat,
                destinationLon: destination.destinationLon,
                destinationName: destination.destinationName
            )
        }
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
