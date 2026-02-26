//
//  NearbyStopsModels.swift
//  bus-tracker
//
//  Data models for OpenTripPlanner stopsByRadius GraphQL query
//

import Foundation

// MARK: - Response Wrapper

/// Top-level response from the GraphQL API
struct NearbyStopsResponse: Codable {
    let data: NearbyStopsData
}

/// Data container for the stopsByRadius fields
struct NearbyStopsData: Codable {
    /// Nearby stops within the primary search radius (e.g., 300m)
    let nearby: StopsByRadius

    /// Expanded search with larger radius (e.g., 800m)
    let expanded: StopsByRadius
}

// MARK: - Connection and Edges

/// Connection containing multiple stop results
struct StopsByRadius: Codable {
    let edges: [StopEdge]
}

/// Edge wrapper for each stop result
struct StopEdge: Codable {
    let node: StopNode
}

// MARK: - Stop Node

/// A stop result with distance information
struct StopNode: Codable {
    /// The bus stop information
    let stop: Stop

    /// Distance from search location in meters
    let distance: Double
}

// MARK: - Stop

/// A bus stop location
struct Stop: Codable {
    /// GTFS identifier (e.g., "BobcatShuttle:Quad")
    let gtfsId: String

    /// Human-readable stop name (e.g., "Quad Bus Loop")
    let name: String

    /// Latitude coordinate
    let lat: Double

    /// Longitude coordinate
    let lon: Double
}
