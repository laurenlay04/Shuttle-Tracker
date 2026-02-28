import SwiftUI
import MapKit

struct MapHomeView: View {
    private enum Modal: String, Identifiable {
        case destinationSearch

        var id: String { rawValue }
    }

    private static let minimumSheetHeight: CGFloat = 120
    private let compactDetent: PresentationDetent = .height(Self.minimumSheetHeight)
    @State private var selectedDetent: PresentationDetent = .height(Self.minimumSheetHeight)
    @State private var activeModal: Modal?
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)

    // Navigation state
    @State private var navigationPath = NavigationPath()
    @State private var selectedDestination: MKMapItem?
    @StateObject private var locationManager = LocationManager()

    var body: some View {
        Map(position: $position)
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .ignoresSafeArea()
            .overlay(alignment: .bottomTrailing) {
                Button {
                    position = .userLocation(fallback: .automatic)
                } label: {
                    Image(systemName: "location")
                        .font(.system(size: 22))
                        .foregroundStyle(.black)
                        .padding(14)
                        .background(.white)
                        .clipShape(Circle())
                        .shadow(radius: 4)
                }
                .padding(.trailing, 16)
                .padding(.bottom, MapHomeView.minimumSheetHeight + 16)
            }
            .sheet(isPresented: .constant(true)) {
                NavigationStack(path: $navigationPath) {
                    WhereToSheetView {
                        activeModal = .destinationSearch
                    }
                    .navigationDestination(for: TripPlanDestination.self) { destination in
                        TripPlansView(
                            originLat: destination.originLat,
                            originLon: destination.originLon,
                            destinationLat: destination.destinationLat,
                            destinationLon: destination.destinationLon,
                            destinationName: destination.destinationName
                        )
                    }
                }
                .presentationDetents([compactDetent, .large], selection: $selectedDetent)
                .presentationDragIndicator(.visible)
                .presentationBackground(.white)
                .presentationBackgroundInteraction(.enabled(upThrough: compactDetent))
                .interactiveDismissDisabled()
                .fullScreenCover(item: $activeModal) { modal in
                    switch modal {
                    case .destinationSearch:
                        DestinationSearchView(
                            onDestinationSelected: { destination in
                                // Callback: user selected a destination
                                selectedDestination = destination
                                activeModal = nil  // Dismiss search

                                // Navigate to trip plans if location available
                                if let userLocation = locationManager.location {
                                    let tripDestination = TripPlanDestination(
                                        originLat: userLocation.coordinate.latitude,
                                        originLon: userLocation.coordinate.longitude,
                                        destinationLat: destination.placemark.coordinate.latitude,
                                        destinationLon: destination.placemark.coordinate.longitude,
                                        destinationName: destination.name ?? "Selected Location"
                                    )
                                    navigationPath.append(tripDestination)
                                }
                            },
                            sheetDetent: $selectedDetent
                        )
                    }
                }
            }
            .onAppear {
                // Request location permission when view appears
                locationManager.requestPermission()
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
