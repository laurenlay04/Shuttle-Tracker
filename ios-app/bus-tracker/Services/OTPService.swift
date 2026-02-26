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
}
