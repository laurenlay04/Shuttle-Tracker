//
//  VehicleService.swift
//  bus-tracker
//
//  Service for fetching live vehicle positions from shuttle server
//

import Foundation

enum VehicleServiceError: Error {
    case invalidURL
    case invalidResponse
    case decodingError(Error)
    case networkError(Error)
    case httpError(statusCode: Int)
}

class VehicleService {

    static let shared = VehicleService()

    private init() {}

    // MARK: - Public API Methods

    /// Fetches all active vehicles with their current positions
    /// - Returns: VehiclesResponse containing active vehicles and metadata
    /// - Throws: VehicleServiceError for any failures
    func fetchActiveVehicles() async throws -> VehiclesResponse {

        // Build URL
        guard let url = URL(string: "\(Config.vehicleServerURL)/vehicles/active") else {
            throw VehicleServiceError.invalidURL
        }

        // Create request
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        // Execute request
        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            // Validate HTTP response
            guard let httpResponse = response as? HTTPURLResponse else {
                throw VehicleServiceError.invalidResponse
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                throw VehicleServiceError.httpError(statusCode: httpResponse.statusCode)
            }

            // Decode response
            do {
                let decoder = JSONDecoder()
                return try decoder.decode(VehiclesResponse.self, from: data)
            } catch {
                throw VehicleServiceError.decodingError(error)
            }

        } catch let error as VehicleServiceError {
            throw error
        } catch {
            throw VehicleServiceError.networkError(error)
        }
    }

    /// Fetches a specific vehicle by ID
    /// - Parameter vehicleId: The vehicle identifier to fetch
    /// - Returns: Vehicle if found in active vehicles
    /// - Throws: VehicleServiceError for any failures
    func fetchVehicle(byId vehicleId: String) async throws -> Vehicle? {
        let response = try await fetchActiveVehicles()
        return response.vehicles.first { $0.vehicleId == vehicleId }
    }

    /// Fetches all vehicles on a specific route
    /// - Parameter routeId: The route identifier
    /// - Returns: Array of vehicles on that route
    /// - Throws: VehicleServiceError for any failures
    func fetchVehicles(onRoute routeId: String) async throws -> [Vehicle] {
        let response = try await fetchActiveVehicles()
        return response.vehicles.filter { $0.routeId == routeId }
    }

    /// Fetches all vehicles within a radius of a coordinate
    /// - Parameters:
    ///   - latitude: Center latitude
    ///   - longitude: Center longitude
    ///   - radiusMeters: Search radius in meters
    /// - Returns: Array of vehicles within the radius
    /// - Throws: VehicleServiceError for any failures
    func fetchNearbyVehicles(
        latitude: Double,
        longitude: Double,
        radiusMeters: Double = 1000
    ) async throws -> [Vehicle] {
        let response = try await fetchActiveVehicles()

        return response.vehicles.filter { vehicle in
            let distance = calculateDistance(
                lat1: latitude,
                lon1: longitude,
                lat2: vehicle.latitude,
                lon2: vehicle.longitude
            )
            return distance <= radiusMeters
        }
    }

    // MARK: - Private Helper Methods

    /// Calculates distance between two coordinates using Haversine formula
    /// - Parameters:
    ///   - lat1: First latitude
    ///   - lon1: First longitude
    ///   - lat2: Second latitude
    ///   - lon2: Second longitude
    /// - Returns: Distance in meters
    private func calculateDistance(
        lat1: Double,
        lon1: Double,
        lat2: Double,
        lon2: Double
    ) -> Double {
        let earthRadius = 6371000.0 // meters

        let dLat = (lat2 - lat1) * .pi / 180.0
        let dLon = (lon2 - lon1) * .pi / 180.0

        let a = sin(dLat / 2) * sin(dLat / 2) +
                cos(lat1 * .pi / 180.0) * cos(lat2 * .pi / 180.0) *
                sin(dLon / 2) * sin(dLon / 2)

        let c = 2 * atan2(sqrt(a), sqrt(1 - a))

        return earthRadius * c
    }
}
