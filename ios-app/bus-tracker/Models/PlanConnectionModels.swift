//
//  PlanConnectionModels.swift
//  bus-tracker
//
//  Data models for OpenTripPlanner planConnection GraphQL query
//

import Foundation

// MARK: - Response Wrapper

/// Top-level response from the GraphQL API
struct PlanConnectionResponse: Codable {
    let data: PlanConnectionData
}

/// Data container for the planConnection field
struct PlanConnectionData: Codable {
    let planConnection: PlanConnection
}

// MARK: - Connection and Edges

/// Connection containing multiple itinerary options
struct PlanConnection: Codable {
    let edges: [ItineraryEdge]
}

/// Edge wrapper for each itinerary
struct ItineraryEdge: Codable {
    let node: Itinerary
}

// MARK: - Itinerary

/// A complete trip plan from origin to destination
struct Itinerary: Codable {
    /// ISO 8601 timestamp for trip start (e.g., "2024-02-26T14:30:00-06:00")
    let start: String

    /// ISO 8601 timestamp for trip end
    let end: String

    /// Number of times the user needs to transfer between vehicles
    let numberOfTransfers: Int

    /// Total walking distance in meters
    let walkDistance: Double

    /// Individual segments of the trip (walking and transit)
    let legs: [Leg]
}

// MARK: - Leg

/// A single segment of a trip (either walking or taking transit)
struct Leg: Codable {
    /// Mode of transport: "WALK" or "BUS"
    let mode: String

    /// Starting location of this leg
    let from: Location

    /// Ending location of this leg
    let to: Location

    /// Transit route information (nil for WALK legs)
    let route: Route?

    /// Encoded polyline geometry for drawing the route
    let legGeometry: LegGeometry?
}

// MARK: - Location

/// A geographic location with coordinates
struct Location: Codable {
    /// Human-readable name (e.g., "Quad Bus Loop", "Speck Garage")
    let name: String

    /// Latitude coordinate
    let lat: Double

    /// Longitude coordinate
    let lon: Double
}

// MARK: - Route

/// Transit route information for BUS legs
struct Route: Codable {
    /// Short route identifier (e.g., "12", "A")
    let shortName: String

    /// Full route name (e.g., "Campus Shuttle North")
    let longName: String

    /// Hex color code WITHOUT # prefix (e.g., "FF5733")
    /// Note: Add "#" prefix when using in UI
    let color: String
}

// MARK: - Geometry

/// Encoded polyline geometry for a leg
struct LegGeometry: Codable {
    /// Encoded polyline string (needs decoder library to use)
    let points: String

    /// Number of points in the polyline
    let length: Int
}
