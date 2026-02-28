//
//  TripPlansViewModel.swift
//  bus-tracker
//
//  ViewModel for fetching and managing trip plans
//

import Foundation
import Combine

@MainActor
class TripPlansViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var itineraries: [Itinerary] = []
    @Published var isLoading: Bool = false
    @Published var error: String?

    // MARK: - Properties

    let originLat: Double
    let originLon: Double
    let destinationLat: Double
    let destinationLon: Double

    // MARK: - Initialization

    init(originLat: Double, originLon: Double, destinationLat: Double, destinationLon: Double) {
        self.originLat = originLat
        self.originLon = originLon
        self.destinationLat = destinationLat
        self.destinationLon = destinationLon

        // Fetch trip plans on init
        Task {
            await fetchTripPlans()
        }
    }

    // MARK: - Public Methods

    /// Fetches trip plans from the OTP service
    func fetchTripPlans() async {
        isLoading = true
        error = nil

        do {
            let planConnection = try await OTPService.shared.fetchPlanConnection(
                originLat: originLat,
                originLon: originLon,
                destinationLat: destinationLat,
                destinationLon: destinationLon
            )

            itineraries = planConnection.edges.map { $0.node }

        } catch let otpError as OTPServiceError {
            error = formatError(otpError)
        } catch let unknownError {
            error = "Failed to fetch trip plans: \(unknownError.localizedDescription)"
        }

        isLoading = false
    }

    // MARK: - Private Methods

    private func formatError(_ error: OTPServiceError) -> String {
        switch error {
        case .invalidURL:
            return "Invalid server URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .httpError(let statusCode):
            return "Server error (status code: \(statusCode))"
        }
    }
}
