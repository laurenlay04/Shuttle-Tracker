//
//  DestinationSearchView.swift
//  bus-tracker
//
//  Created on 2/24/26.
//

import SwiftUI
import MapKit
import CoreLocation

struct DestinationSearchView: View {
    @State private var searchText: String = ""
    @FocusState private var isSearchFieldFocused: Bool
    @Environment(\.dismiss) private var dismiss

    @StateObject private var locationManager = LocationManager()
    @State private var searchResults: [MKMapItem] = []
    @State private var isSearching: Bool = false
    @State private var currentSearch: MKLocalSearch?
    @State private var debounceTask: Task<Void, Never>?

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                //Search bar
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.primary)
                    }

                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)

                    TextField("Search destination", text: $searchText)
                        .focused($isSearchFieldFocused)
                        .textFieldStyle(.plain)

                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(10)
                .shadow(radius: 5)
                .padding(.horizontal)
                .padding(.top, 12)

                // Search results list
                if !searchText.isEmpty {
                    ScrollView {
                        if isSearching {
                            ProgressView()
                                .padding()
                                .frame(maxWidth: .infinity)
                        } else if searchResults.isEmpty {
                            Text("No results found")
                                .foregroundColor(.gray)
                                .padding()
                                .frame(maxWidth: .infinity)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(searchResults, id: \.self) { result in
                                    SearchResultRow(
                                        title: result.name ?? "Unknown",
                                        subtitle: formatAddress(result.placemark)
                                    )
                                    .onTapGesture {
                                        handleDestinationSelected(result)
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxHeight: 300)
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                    .padding(.top, 8)
                }

                Spacer()
                    .frame(height: 20)
            }
            .background(Color(.systemGray6))
        }
        .onAppear {
            isSearchFieldFocused = true
            locationManager.requestPermission()
        }
        .onChange(of: searchText) { _, newValue in
            // Cancel previous debounce task and search
            debounceTask?.cancel()
            currentSearch?.cancel()

            if !newValue.isEmpty {
                // Debounce: wait 0.3 seconds before searching
                debounceTask = Task {
                    try? await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds

                    // Check if task was cancelled
                    guard !Task.isCancelled else { return }

                    // Perform search on main thread
                    await MainActor.run {
                        performSearch(query: newValue)
                    }
                }
            } else {
                searchResults = []
                isSearching = false
            }
        }
    }

    private func performSearch(query: String) {
        isSearching = true

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query

        // Use user's location to bias results if available
        if let userLocation = locationManager.location {
            let region = MKCoordinateRegion(
                center: userLocation.coordinate,
                latitudinalMeters: 50000,  // 50km radius
                longitudinalMeters: 50000
            )
            request.region = region
        }

        let search = MKLocalSearch(request: request)
        currentSearch = search

        search.start { [self] response, error in
            // Only update results if this search is still the current one
            guard search == currentSearch else { return }

            isSearching = false

            if let error = error {
                // Ignore cancellation errors
                if (error as NSError).code == -3 {
                    return
                }
                print("Search error: \(error.localizedDescription)")
                searchResults = []
                return
            }

            searchResults = response?.mapItems ?? []
        }
    }

    private func formatAddress(_ placemark: MKPlacemark) -> String {
        var components: [String] = []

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

    //Later, use this to set as destination in route plan
    private func handleDestinationSelected(_ destination: MKMapItem) {
        let address = formatAddress(destination.placemark)
        print("Selected destination: \(destination.name ?? "Unknown") at \(address)")
        print("Coordinates: \(destination.placemark.coordinate.latitude), \(destination.placemark.coordinate.longitude)")
    }
}

#Preview {
    DestinationSearchView()
}
