import Foundation 
import CoreLocation

@MainActor
class HomeViewModel: ObservableObject 
{

// MARK: Published properties to update the UI
    // Live bus/shuttle positions fetched from VehicleService 
    @Published var vehicles: [Vehicle] = []

    // Bus stops near users current location 
    @Published var stops: [Stop] = []

    // Any fetch error to surface to the user 
    @Published var error: String?

// MARK: Private Properties

    // Reference to the polling loop so we can cancel it when the view disappears
    private var pollingTask: Task<Void, Never>?

// MARK: Vehicle Polling 

    // Starts live polling of vehicles from VehicleService
    func startPollingVehicles() {}

    // Stops live polling of vehicles from VehicleService
    func stopPollingVehicles() {}

// MARK: Stops

    // Fetches bus stops near the users current location from OTP and updates the published array
    func fetchNearbyStops(for location: CLLocation) {}

// MARK: Private  

    // Fetches active vehicles from VehicleService and updates the published array
    private func fetchVehicles() async {}
}
