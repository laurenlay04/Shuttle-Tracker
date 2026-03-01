import Foundation 
import CoreLocation
import Combine

class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate 
{
    // Single shared instance to avoid multiple CLLocationManagers running at once
    static let shared = LocationService()

    // The underlying Apple location manager — kept private so nothing bypasses our API
    private let manager = CLLocationManager()

    // The most recent GPS location received from the system
    @Published var location: CLLocation?

    // The current authorization status for location permissions
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    override init() 
    {
        super.init()
        manager.delegate = self 
        manager.desiredAccuracy = kCLLocationAccuracyBest
        authorizationStatus = manager.authorizationStatus
    }
    // Shows the system permission prompt to the user 
    func requestPermission() 
    {
        manager.requestWhenInUseAuthorization()
    }

    // Starts receiving live GPS updates
    func startUpdatingLocation() 
    {
        manager.startUpdatingLocation()
    }

    // Pauses GPS updates 
    func stopUpdatingLocation() 
    {
        manager.stopUpdatingLocation()
    }

    // MARK: - CLLocationManagerDelegate

    // Fires when the user changes location permissions - update the authorization status and start location updates if authorized
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) 
    {
        authorizationStatus = manager.authorizationStatus
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways 
        {
            startUpdatingLocation()
        }
    }

    // Fires every time a new GPS location is received - update the published location property
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) 
    {
        location = locations.last
    }

    // Fires if GPS fails - log the error for debugging purposes
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) 
    {
        print("LocationService error: \(error.localizedDescription)")
    }
}