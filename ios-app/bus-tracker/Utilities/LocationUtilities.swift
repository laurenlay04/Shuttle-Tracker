//
//  LocationUtilities.swift
//  bus-tracker
//
//  Utilities for location-based operations
//

import Foundation
import CoreLocation

enum LocationUtilities {

    /// Fetches the nearest point of interest or place name for given coordinates
    /// - Parameters:
    ///   - latitude: The latitude coordinate
    ///   - longitude: The longitude coordinate
    /// - Returns: The nearest place name, or nil if not found
    static func fetchNearestPOI(latitude: Double, longitude: Double) async -> String? {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        return await fetchNearestPOI(for: location)
    }

    /// Fetches the nearest point of interest or place name for a CLLocation
    /// - Parameter location: The CLLocation to reverse geocode
    /// - Returns: The nearest place name, or nil if not found
    static func fetchNearestPOI(for location: CLLocation) async -> String? {
        let geocoder = CLGeocoder()

        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            guard let placemark = placemarks.first else {
                return nil
            }

            // Try to get the most specific place name available
            // Priority: name > area of interest > thoroughfare
            if let name = placemark.name {
                return name
            } else if let areasOfInterest = placemark.areasOfInterest, let poi = areasOfInterest.first {
                return poi
            } else if let thoroughfare = placemark.thoroughfare {
                return thoroughfare
            }

            return nil
        } catch {
            print("Reverse geocoding failed: \(error.localizedDescription)")
            return nil
        }
    }

    /// Fetches a formatted address for given coordinates
    /// - Parameters:
    ///   - latitude: The latitude coordinate
    ///   - longitude: The longitude coordinate
    /// - Returns: A formatted address string, or nil if not found
    static func fetchFormattedAddress(latitude: Double, longitude: Double) async -> String? {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        let geocoder = CLGeocoder()

        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            guard let placemark = placemarks.first else {
                return nil
            }

            // Build address from components
            var addressComponents: [String] = []

            if let thoroughfare = placemark.thoroughfare {
                addressComponents.append(thoroughfare)
            }
            if let locality = placemark.locality {
                addressComponents.append(locality)
            }
            if let administrativeArea = placemark.administrativeArea {
                addressComponents.append(administrativeArea)
            }

            return addressComponents.isEmpty ? nil : addressComponents.joined(separator: ", ")
        } catch {
            print("Address geocoding failed: \(error.localizedDescription)")
            return nil
        }
    }
}

// MARK: - CLLocation Extension

extension CLLocation {

    /// Convenience property to fetch the nearest POI for this location
    var nearestPOI: String? {
        get async {
            await LocationUtilities.fetchNearestPOI(for: self)
        }
    }
}
