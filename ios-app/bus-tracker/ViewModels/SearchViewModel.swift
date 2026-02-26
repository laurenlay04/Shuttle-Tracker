//
//  SearchViewModel.swift
//  bus-tracker
//
//  ViewModel for destination search functionality
//

import Foundation
import MapKit
import CoreLocation
import Combine
import Contacts

class SearchViewModel: ObservableObject {

    // MARK: - Published State

    /// Current search results from MapKit
    @Published var searchResults: [MKMapItem] = []

    /// Whether a search is currently in progress
    @Published var isSearching: Bool = false

    /// Error message to display to user (if any)
    @Published var errorMessage: String?

    // MARK: - Private Properties

    /// Current active search (used for cancellation)
    private var currentSearch: MKLocalSearch?

    /// Debounce task to delay search execution
    private var debounceTask: Task<Void, Never>?

    /// Debounce delay in nanoseconds (default: 0.3 seconds)
    private let debounceDelay: UInt64 = 300_000_000

    // MARK: - Public Methods

    /// Performs a debounced search for the given query
    /// - Parameters:
    ///   - query: The search text entered by the user
    ///   - userLocation: Optional user location to bias results
    func search(query: String, userLocation: CLLocation?) {
        // Cancel any existing search
        cancelSearch()

        // Clear results if query is empty
        guard !query.isEmpty else {
            searchResults = []
            isSearching = false
            errorMessage = nil
            return
        }

        // Debounce: wait before executing search
        debounceTask = Task {
            do {
                try await Task.sleep(nanoseconds: debounceDelay)

                // Check if task was cancelled during sleep
                guard !Task.isCancelled else { return }

                // Perform the actual search
                executeSearch(query: query, userLocation: userLocation)
            } catch {
                // Task was cancelled or sleep was interrupted
                return
            }
        }
    }

    /// Cancels any ongoing search operations
    func cancelSearch() {
        debounceTask?.cancel()
        currentSearch?.cancel()
    }

    /// Formats a map item's address into a human-readable string
    /// - Parameter mapItem: The MKMapItem to format
    /// - Returns: Formatted address string (e.g., "123 Main St, Austin, TX")
    func formatAddress(_ mapItem: MKMapItem) -> String {
        var components: [String] = []

        let placemark = mapItem.placemark

        if let street = placemark.thoroughfare {
            components.append(street)
        }
        if let city = placemark.locality {
            components.append(city)
        }
        if let state = placemark.administrativeArea {
            components.append(state)
        }

        return components.isEmpty ? "Address unavailable" : components.joined(separator: ", ")
    }

    // MARK: - Private Methods

    /// Executes the actual MapKit search
    /// - Parameters:
    ///   - query: The search query string
    ///   - userLocation: Optional user location to bias results
    private func executeSearch(query: String, userLocation: CLLocation?) {
        isSearching = true
        errorMessage = nil

        // Create search request
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query

        // Bias results to user's location if available
        if let userLocation = userLocation {
            let region = MKCoordinateRegion(
                center: userLocation.coordinate,
                latitudinalMeters: 50000,  // 50km radius
                longitudinalMeters: 50000
            )
            request.region = region
        }

        // Execute search
        let search = MKLocalSearch(request: request)
        currentSearch = search

        search.start { [weak self] response, error in
            guard let self = self else { return }

            Task { @MainActor in
                // Only update if this search is still current
                guard search == self.currentSearch else { return }

                self.isSearching = false

                // Handle errors
                if let error = error {
                    // Ignore cancellation errors
                    if (error as NSError).code == -3 {
                        return
                    }
                    self.errorMessage = "Search failed: \(error.localizedDescription)"
                    self.searchResults = []
                    return
                }

                // Update results
                self.searchResults = response?.mapItems ?? []
                self.errorMessage = nil
            }
        }
    }
}
