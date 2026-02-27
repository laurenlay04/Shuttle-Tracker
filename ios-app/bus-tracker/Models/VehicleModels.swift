//
//  VehicleModels.swift
//  bus-tracker
//
//  Data models for live vehicle positions from shuttle server
//

import Foundation

// MARK: - Response Wrapper

/// Response from /vehicles/active endpoint
struct VehiclesResponse: Codable {
    /// Total number of active vehicles
    let count: Int

    /// Last update time (e.g., "20:45:24")
    let lastUpdated: String

    /// List of active vehicles
    let vehicles: [Vehicle]
}

// MARK: - Vehicle

/// Represents a live bus/shuttle vehicle
struct Vehicle: Codable {
    /// Hex color code for the route (includes # prefix)
    let color: String

    /// Vehicle heading in degrees (0-360)
    let heading: Double

    /// Current latitude
    let latitude: Double

    /// Current longitude
    let longitude: Double

    /// Route identifier
    let routeId: String

    /// Human-readable route name (e.g., "Wonder World", "Campus Connect")
    let routeName: String

    /// Vehicle status (e.g., "IN_SERVICE")
    let status: String

    /// Last position update timestamp (e.g., "08:45 PM")
    let timestamp: String

    /// Trip identifier
    let tripId: String

    /// Vehicle identifier
    let vehicleId: String

    /// Vehicle display name (e.g., "415", "431")
    let vehicleName: String

    // MARK: - Coding Keys

    enum CodingKeys: String, CodingKey {
        case color
        case heading
        case latitude
        case longitude
        case routeId = "route_id"
        case routeName = "route_name"
        case status
        case timestamp
        case tripId = "trip_id"
        case vehicleId = "vehicle_id"
        case vehicleName = "vehicle_name"
    }
}

// MARK: - Identifiable Extension

extension Vehicle: Identifiable {
    var id: String { vehicleId }
}

// MARK: - Helper Properties

extension Vehicle {
    /// Whether the vehicle is currently in service
    var isInService: Bool {
        status == "IN_SERVICE"
    }

    /// Formatted display name with route (e.g., "Bus 415 - Wonder World")
    var displayName: String {
        "Bus \(vehicleName) - \(routeName)"
    }
}
