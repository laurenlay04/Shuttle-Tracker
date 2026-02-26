//
//  OTPService.swift
//  bus-tracker
//
//  Service for making GraphQL requests to OpenTripPlanner
//

import Foundation

enum OTPServiceError: Error {
    case invalidURL
    case invalidResponse
    case decodingError(Error)
    case networkError(Error)
    case httpError(statusCode: Int)
}

class OTPService {

    static let shared = OTPService()

    private init() {}

    // MARK: - GraphQL File Loading

    /// Loads a GraphQL query from a .graphql file in the app bundle
    /// - Parameter filename: Name of the file without extension (e.g., "planConnection")
    /// - Returns: The GraphQL query string
    /// - Throws: OTPServiceError.invalidResponse if file not found
    private func loadGraphQLQuery(named filename: String) throws -> String {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "graphql") else {
            throw OTPServiceError.invalidResponse
        }
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// Executes a GraphQL query against the OpenTripPlanner API
    /// - Parameters:
    ///   - query: The GraphQL query string
    ///   - variables: Optional variables for the GraphQL query
    ///   - responseType: The type to decode the response into
    /// - Returns: Decoded response of type T
    /// - Throws: OTPServiceError for any failures
    private func executeQuery<T: Decodable>(
        query: String,
        variables: [String: Any]? = nil,
        responseType: T.Type
    ) async throws -> T {

        // Validate URL
        guard let url = URL(string: Config.otpBaseURL) else {
            throw OTPServiceError.invalidURL
        }

        // Create request
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Create request body with query and optional variables
        var body: [String: Any] = ["query": query]
        if let variables = variables {
            body["variables"] = variables
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        // Execute request
        let (data, response) = try await URLSession.shared.data(for: request)

        // Validate HTTP response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw OTPServiceError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw OTPServiceError.httpError(statusCode: httpResponse.statusCode)
        }

        // Decode response
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            throw OTPServiceError.decodingError(error)
        }
    }

    // MARK: - Public API Methods

    /// Fetches trip plans from origin to destination using the planConnection GraphQL query
    /// - Parameters:
    ///   - originLat: Origin latitude
    ///   - originLon: Origin longitude
    ///   - destinationLat: Destination latitude
    ///   - destinationLon: Destination longitude
    ///   - maxItineraries: Maximum number of itineraries to return (default: 5)
    /// - Returns: PlanConnection containing multiple trip options
    /// - Throws: OTPServiceError for any failures
    func fetchPlanConnection(
        originLat: Double,
        originLon: Double,
        destinationLat: Double,
        destinationLon: Double,
        maxItineraries: Int = 5
    ) async throws -> PlanConnection {

        // Load the GraphQL query from planConnection.graphql file
        let query = try loadGraphQLQuery(named: "planConnection")

        // Define variables for the query
        // Note: Coordinates are passed as Double but the GraphQL schema
        // expects CoordinateValue! type, which accepts numeric values
        let variables: [String: Any] = [
            "originLat": originLat,
            "originLon": originLon,
            "destLat": destinationLat,
            "destLon": destinationLon,
            "first": maxItineraries
        ]

        // Execute the query with variables and extract the planConnection from the response
        let response = try await executeQuery(
            query: query,
            variables: variables,
            responseType: PlanConnectionResponse.self
        )

        return response.data.planConnection
    }

    /// Fetches nearby bus stops using the nearestStops GraphQL query
    /// - Parameters:
    ///   - latitude: User's current latitude
    ///   - longitude: User's current longitude
    ///   - radius: Primary search radius in meters (default: 300m = ~3 min walk)
    ///   - expandedRadius: Expanded search radius in meters (default: 800m)
    /// - Returns: NearbyStopsData containing nearby and expanded stop results
    /// - Throws: OTPServiceError for any failures
    func fetchNearbyStops(
        latitude: Double,
        longitude: Double,
        radius: Int = 300,
        expandedRadius: Int = 800
    ) async throws -> NearbyStopsData {

        // Load the GraphQL query from nearestStops.graphql file
        let query = try loadGraphQLQuery(named: "nearestStops")

        // Define variables for the query
        let variables: [String: Any] = [
            "lat": latitude,
            "lon": longitude,
            "radius": radius,
            "expandedRadius": expandedRadius
        ]

        // Execute the query with variables and extract the data from the response
        let response = try await executeQuery(
            query: query,
            variables: variables,
            responseType: NearbyStopsResponse.self
        )

        return response.data
    }
}
